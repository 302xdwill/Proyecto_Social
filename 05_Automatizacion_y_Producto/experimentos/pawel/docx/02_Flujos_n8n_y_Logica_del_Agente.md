# 02 — Flujos de n8n y Lógica Detallada del Agente

El bot está estructurado en **3 workflows modulares** (48 nodos en total) ubicados en `workflows/`:
1. **`bot_whatsapp_cetpro_pawel.json`** *(36 nodos)* — Flujo principal de recepción, seguridad, multimodalidad, buffer, catálogo en vivo, AI Agent y respuesta.
2. **`subworkflow_guardar_prospecto.json`** *(4 nodos)* — Herramienta (`Tool`) para registrar/actualizar prospectos en Google Sheets sin duplicados.
3. **`subworkflow_derivar_secretaria.json`** *(8 nodos)* — Herramienta (`Tool`) para pausar el bot, registrar auditoría en PostgreSQL y alertar a secretaría.

---

## 1. Diagrama Completo del Flujo Principal

```mermaid
flowchart TD
    A["1. Webhook Evolution API<br/>POST /webhook/cetpro-whatsapp"] --> B["2. Filtro Seguridad y Normalización<br/>(Grupos, @lid/remoteJidAlt, Lista Blanca, Límite Audio)"]
    B --> C{"3. Enrutador de Seguridad"}

    C -->|"ignore"| Z0["Fin silencioso (0 tokens)"]
    C -->|"fromMe (si HUMAN_PAUSE_ENABLED=true)"| F1["Esperar 2 s (Anti-Race Condition)"]
    F1 --> F2["Redis GET bot_msg:id"]
    F2 --> F3{"¿Es respuesta manual<br/>de secretaría?"}
    F3 -->|"Sí (null)"| F4["Redis SET modo_humano:tel (12 h)"]
    F3 -->|"No (eco del bot)"| Z1["Ignorar eco"]

    C -->|"audioLargo (> 90 s)"| AL1["Enviar aviso amable por Evolution API"]
    AL1 --> AL2["Redis SET bot_msg:id (60 s)"]

    C -->|"procesar"| M1["Redis GET modo_humano:tel"]
    M1 --> M2{"¿Bot activo?"}
    M2 -->|"No (pausado)"| Z2["Silencio total"]
    M2 -->|"Sí"| MM{"4. Tipo de Mensaje"}

    MM -->|"texto"| T1["Normalizar Texto"]
    MM -->|"audio"| A1["Gemini 4 REST (thinking: low)<br/>Transcribir Audio base64"] --> A2["Extraer Transcripción"]
    MM -->|"imagen"| I1["Gemini 4 REST (thinking: low)<br/>Describir Imagen / Detectar Voucher"] --> I2["Extraer Descripción"]

    T1 --> BF1["5. Redis RPUSH buffer_msgs:tel"]
    A2 --> BF1
    I2 --> BF1
    BF1 --> BF2["Redis SET buffer_latest:tel = messageId"]
    BF2 --> BF3["Esperar Ráfaga (4 s)"]
    BF3 --> BF4{"¿Sigue siendo el último<br/>mensaje de la ráfaga?"}
    BF4 -->|"No"| Z3["Detener (el último procesa todo)"]
    BF4 -->|"Sí"| BF5["Redis GET lista + DELETE buffer"]

    BF5 --> GS["6. Google Sheets — Leer Catálogo<br/>(Hoja Oferta_Academica en vivo)"]
    GS --> PA["7. Preparar Input Agente<br/>(Filtra Inactivos + Arma Contexto)"]
    PA --> AG["8. AI Agent — Admisiones CETPRO"]

    LLM["Google Gemini Chat Model<br/>(gemini-4-hydrogen | maxTokens: 8192)"] -.->|"ai_languageModel"| AG
    MEM["Postgres Chat Memory<br/>(últimos 10 turnos por teléfono)"] -.->|"ai_memory"| AG
    TOOL1["Tool: guardar_prospecto"] -.->|"ai_tool"| AG
    TOOL2["Tool: derivar_secretaria"] -.->|"ai_tool"| AG

    AG --> P1["9. Evolution API — Escribiendo..."]
    P1 --> P2["Pausa Humanizada (2 s)"]
    P2 --> P3["Evolution API — Enviar Respuesta<br/>(con fallback anti-texto-vacío)"]
    P3 --> E1["Redis SET bot_msg:id (60 s)"]
    P3 --> E2["Postgres INSERT qa_event_logs"]
```

---

## 2. Desglose Capa por Capa del Flujo Principal

### Capa 1 — Recepción y Filtro de Seguridad (`Webhook Evolution API` → `Filtro Seguridad y Normalización`)
- **Respuesta inmediata (`responseMode: onReceived`):** n8n responde `HTTP 200` de inmediato a Evolution API para evitar reintentos y ejecuciones duplicadas.
- **Descarte de ruido:** Ignora eventos distintos de `messages.upsert`, grupos (`@g.us`), estados (`status@broadcast`), canales (`@newsletter`) y mensajes vacíos/stickers/reacciones.
- **Resolución moderna `@lid` de WhatsApp:** WhatsApp 2026 envía chats con identificador `remoteJid: "...@lid"` y el teléfono real en `remoteJidAlt: "519...@s.whatsapp.net"`. El nodo prioriza `remoteJidAlt` cuando está presente para extraer el teléfono limpio (`phone`), manteniendo compatibilidad con ambos formatos en la lista blanca.
- **Lista Blanca configurable (`WHITELIST_ENABLED` + `WHITELIST_NUMBERS`):** En pruebas con número personal, bloquea cualquier número externo antes de tocar Redis, Google Sheets o Gemini (costo = 0).
- **Control de duración de audio (`MAX_AUDIO_SECONDS=90`):** Si una nota de voz excede 90 segundos, el enrutador corta antes de invocar a la IA y solicita amablemente un mensaje más breve.

### Capa 2 — Control Anti-Bucle y Modo Humano (`fromMe` + Redis)
- **Problema técnico resuelto:** Al enviar una respuesta desde el bot vía Evolution API, WhatsApp emite un eco `messages.upsert` con `fromMe: true`. Sin control, el bot se confundiría con la secretaria y se autopausaría en su primer mensaje.
- **Solución implementada:**
  1. Cada mensaje que envía el bot guarda inmediatamente su `key.id` en Redis (`bot_msg:<id>`, TTL 60 s).
  2. Cuando llega un evento `fromMe: true`, la rama espera **2 segundos** *(protección anti-race condition para dar margen a que el envío termine de escribir en Redis)* y consulta `bot_msg:<id>`.
  3. Si la llave existe → es eco del propio bot → **se ignora**.
  4. Si la llave es `null` → escribió una secretaria manualmente desde el celular → se activa `modo_humano:<telefono>` por **12 horas** (`43200 s`) para ese número específico.
- **Interruptor para pruebas (`HUMAN_PAUSE_ENABLED`):** Permite desactivar temporalmente (`false`) la pausa en entorno de desarrollo y reactivarla (`true`) en producción sin modificar el flujo.

### Capa 3 — Pre-procesamiento Multimodal (Texto, Audio e Imagen)
Evolution API envía los archivos multimedia codificados en Base64 (`webhookBase64: true`) dentro del mismo webhook:
- **Texto:** Pasa directo tras limpieza básica (`conversation` o `extendedTextMessage.text`).
- **Audio (`audioMessage`):** Un nodo HTTP Request llama directamente a `POST https://generativelanguage.googleapis.com/v1beta/interactions` con `model: "gemini-4-hydrogen"`, `thinking_level: "low"` y el audio inline en Base64 (`audio/ogg`). El resultado se etiqueta como `[Nota de voz transcrita]: ...`.
- **Imagen (`imageMessage`):** Llama a la misma API Interactions con `thinking_level: "low"` instruyendo describir la imagen e **identificar explícitamente si parece un comprobante de pago (Yape/Plin/voucher)** sin validar jamás su autenticidad. El resultado se etiqueta como `[Imagen enviada por el postulante: ...]`.

### Capa 4 — Buffer / Debounce de Ráfagas en Redis (`DEBOUNCE_SECONDS=4`)
En WhatsApp los usuarios envían varios mensajes cortos seguidos (*"Hola"*, *"info"*, *"de gastronomía"*, *"por favor"*).
1. Cada ejecución apila su texto normalizado con `RPUSH` en `buffer_msgs:<telefono>` y sobrescribe `buffer_latest:<telefono>` con su propio `messageId`.
2. Espera `4 segundos` (`Esperar Ráfaga`).
3. Al despertar, compara `buffer_latest:<telefono>` con su propio `messageId`:
   - Si llegó otro mensaje después → **termina sin gastar tokens**.
   - Si sigue siendo el último → lee toda la lista, borra el buffer y concatena todos los mensajes en un solo turno.

### Capa 5 — Lectura en Vivo del Catálogo (`Google Sheets — Leer Catálogo`)
- Antes de invocar al agente, el flujo consulta en tiempo real la hoja **`Oferta_Academica`** de Google Sheets (`continueOnFail: true`, `alwaysOutputData: true`).
- `Preparar Input Agente` filtra las filas con `estado === "Inactivo"` y formatea todos los campos (`id`, `carrera`, `costo`, `ingreso`, `salida`, `dias`, `inicio_clases`, `fin_clases`, `duracion`, `temarios`, `beneficios`, `tipo`, `estado`) dentro del contexto del turno.
- **Resiliencia QA:** Si Google Sheets falla temporalmente, inyecta un aviso de sistema indicando al bot que **no invente datos** y derive a secretaría.

### Capa 6 — AI Agent, Memoria y Herramientas (`AI Agent — Admisiones CETPRO`)
- **Modelo (`ai_languageModel`):** `Google Gemini Chat Model` (`models/gemini-4-hydrogen`, `temperature: 0.2`, `maxOutputTokens: 8192`).
- **Memoria (`ai_memory`):** `Postgres Chat Memory` en la base `cetpro_bot`, llave personalizada `sessionKey = phone`, ventana de **10 turnos** (`n8n_chat_histories`).
- **Herramienta 1 — `guardar_prospecto` (`subworkflow_guardar_prospecto.json`):**
  - Recibe `telefono`, `nombre`, `carrera_interes`, `turno_preferido`, `estado`, `notas`.
  - Normaliza el número y añade marca de tiempo en zona horaria `America/Lima`.
  - Ejecuta `appendOrUpdate` en la pestaña **`Prospectos`** haciendo coincidir la columna **`telefono`** (evita duplicados cuando un interesado escribe varias veces).
- **Herramienta 2 — `derivar_secretaria` (`subworkflow_derivar_secretaria.json`):**
  - Recibe `telefono`, `nombre`, `motivo` y `resumen`.
  - Activa `modo_humano:<telefono>` en Redis con TTL configurado (`HUMAN_MODE_TTL_SECONDS`).
  - Inserta registro persistente en la tabla PostgreSQL `human_handoffs`.
  - Si `SECRETARY_ALERT_NUMBER` está definido, envía una alerta estructurada por WhatsApp a secretaría y registra el `messageId` de la alerta en Redis (`bot_msg:<id>`) para evitar bucles.

### Capa 7 — Envío Humanizado y Auditoría QA
1. Envía estado `"composing"` (*escribiendo...*) vía `/chat/sendPresence/{instance}` (`continueOnFail: true`).
2. Aplica pausa humanizada de **2 segundos**.
3. Envía el mensaje vía `/message/sendText/{instance}` con un respaldo de texto en caso de salida vacía.
4. En paralelo: registra `bot_msg:<id>` en Redis (TTL 60 s) e inserta el registro de auditoría en `qa_event_logs` (`chars_in`, `chars_out`, `message_type`).
