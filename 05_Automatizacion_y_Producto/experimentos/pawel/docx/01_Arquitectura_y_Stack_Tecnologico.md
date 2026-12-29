# 01 — Arquitectura y Stack Tecnológico del Bot WhatsApp

## 1. Visión General de la Arquitectura

El asistente automatizado de atención al cliente para **CETPRO CREAR** está diseñado bajo una arquitectura modular orientada a eventos (*event-driven*), completamente contenedorizada con **Docker Compose** para desarrollo y pruebas locales a **S/ 0.00**, y preparada para migración directa a **Railway** (producción Beta 24/7).

```mermaid
flowchart LR
    subgraph Cliente["Canal Externo"]
        WA["WhatsApp del Postulante<br/>(Texto / Audio / Imagen)"]
        Drive["Google Drive / Sheets<br/>(Oferta_Academica + Prospectos)"]
        Gemini["Google Gemini API<br/>(gemini-4-hydrogen)"]
    end

    subgraph Docker["Red Interna Docker (cetpro_net — Puertos atados a 127.0.0.1)"]
        Evo["Evolution API v2.3.8<br/>:8080 (WhatsApp Baileys)"]
        N8N["n8n Community Edition<br/>:5678 (Orquestador + AI Agent)"]
        PG[("PostgreSQL 16<br/>interno :5432 | host :5435<br/>DBs: cetpro_bot, evolution, n8n")]
        RD[("Redis 7 (AOF)<br/>:6379<br/>DB 0: Evolution | DB 1: Bot")]
    end

    WA <-->|"Protocolo WhatsApp Web"| Evo
    Evo -->|"Webhook POST<br/>http://n8n:5678/webhook/cetpro-whatsapp"| N8N
    N8N -->|"REST API<br/>http://evolution-api:8080"| Evo
    Evo <--> PG
    Evo <--> RD
    N8N <--> PG
    N8N <--> RD
    N8N <-->|"OAuth2 (Lectura Catálogo + Upsert CRM)"| Drive
    N8N <-->|"HTTPS API Key"| Gemini
```

### Ventaja clave en entorno local
Al ejecutar los 4 servicios dentro de la misma red puente Docker (`cetpro_net`), **Evolution API y n8n se comunican directamente por DNS interno** (`http://n8n:5678` y `http://evolution-api:8080`) **sin necesidad de exponer puertos a internet ni depender de túneles temporales** (`ngrok` o Cloudflare Tunnel) durante el desarrollo local.

---

## 2. Componentes, Versiones Exactas y Justificación Técnica

| Servicio | Imagen Docker / Herramienta | Puerto Interno / Host | Rol en el Sistema | Justificación Técnica |
| :--- | :--- | :---: | :--- | :--- |
| **Orquestador** | `docker.n8n.io/n8nio/n8n:latest` *(v3.6.8)* | `5678` / `127.0.0.1:5678` | Motor de flujos, filtros de seguridad, AI Agent y conectores. | Open Source, ejecuciones ilimitadas sin costo de licencia, nodos nativos LangChain/AI Agent, Postgres, Redis y Google Sheets. |
| **Gateway WhatsApp** | `evoapicloud/evolution-api:v2.3.8` *(nov 2026)* | `8080` / `127.0.0.1:8080` | Conexión a WhatsApp vía QR (Baileys), emisión de webhooks `MESSAGES_UPSERT` con `base64` y envío de mensajes/presencia. | Sin cobro por conversación ni licencia. **Crítico:** debe usarse `v2.3.8` (o superior del namespace oficial `evoapicloud/*`); versiones antiguas (`atendai/*` o `v2.3.7` de dic 2025) pierden eventos en vivo ante los cambios de protocolo 2026 de WhatsApp (`@lid`). |
| **Base de Datos** | `postgres:16-alpine` | `5432` / `127.0.0.1:5435` | Persistencia aislada en 3 bases lógicas (`cetpro_bot`, `evolution`, `n8n`). | Un solo contenedor liviano sirve a todo el stack evitando colisiones de tablas. El puerto externo `5435` evita conflictos con instalaciones locales de PostgreSQL en Windows (`5432`/`5433`). |
| **Caché y Estado** | `redis:7-alpine` *(con `--appendonly yes`)* | `6379` / `127.0.0.1:6379` | Sesiones de Evolution API (DB 0) y control operativo en tiempo real del bot (DB 1). | Operaciones atómicas en milisegundos con expiración automática (TTL) para debounce de ráfagas, prevención de eco `fromMe` y pausas `modo_humano` de 12 horas. |
| **Motor IA** | Google Gemini API (`gemini-4-hydrogen`) | HTTPS | Razonamiento conversacional, llamada a herramientas (Tools) y comprensión multimodal de audios e imágenes. | Ventana de contexto de 1M tokens, soporte nativo de texto/audio/imagen y baja tasa de alucinación. Free Tier en pruebas locales y Paid Tier económico en Beta. |
| **Catálogo y Mini-CRM** | Google Drive / Google Sheets *(vía OAuth2)* | HTTPS | Hoja `Oferta_Academica` (leída en vivo por el bot) y hoja `Prospectos` (escrita automáticamente sin duplicados). | Permite que secretaría actualice precios, fechas y cursos sin tocar código ni n8n, y revise los interesados en tiempo real en una interfaz familiar. |

---

## 3. Arquitectura de Persistencia (PostgreSQL 16 y Redis 7)

### 3.1 Separación de Bases de Datos en PostgreSQL (`postgres/init.sql`)
Para evitar conflictos entre las migraciones de Prisma (Evolution API), las migraciones internas de n8n y los datos del bot, el script `init.sql` crea 3 bases independientes en el primer arranque:

1. **`evolution`**: Exclusiva para tablas Prisma de Evolution API (instancias, mensajes, contactos, chats y webhooks).
2. **`n8n`**: Exclusiva para el estado interno de n8n (workflows, credenciales encriptadas con `N8N_ENCRYPTION_KEY` y registro de ejecuciones).
3. **`cetpro_bot`**: Base operativa del bot, contiene:
   - `n8n_chat_histories` *(creada automáticamente por el nodo Postgres Chat Memory)*: almacena el historial de los últimos 10 turnos por `session_id` (teléfono del postulante).
   - `human_handoffs`: registro persistente de auditoría cada vez que se deriva un chat a secretaría (`phone`, `prospect_name`, `reason`, `summary`, `activated_at`, `expires_at`, `resolved`).
   - `qa_event_logs`: registro estructurado de eventos QA (`created_at`, `phone`, `message_type`, `decision`, `details` en formato `JSONB`) para medir métricas y evidencias del informe final.

### 3.2 Separación de Bases y Llaves en Redis (`redis:7-alpine`)
Redis corre con persistencia AOF (`--appendonly yes`) y contraseña obligatoria (`--requirepass`), dividido en dos espacios lógicos:

- **DB `0` (Evolution API):** Caché interno de sesiones y llaves de Baileys (prefijo `evolution`).
- **DB `1` (Bot n8n):** Estado en tiempo real de la lógica de seguridad y conversación:
  - `bot_msg:<messageId>` *(TTL: 60 s)* → Marca mensajes enviados por el propio bot para distinguirlos de respuestas manuales de secretaría (`fromMe: true`).
  - `modo_humano:<telefono>` *(TTL: `HUMAN_MODE_TTL_SECONDS`, 43200 s = 12 h en producción)* → Pausa automática del bot para ese número específico.
  - `buffer_msgs:<telefono>` *(Lista Redis)* → Acumula los mensajes consecutivos enviados en ráfaga por un postulante.
  - `buffer_latest:<telefono>` *(TTL: 30 s)* → Guarda el `messageId` más reciente de la ráfaga para garantizar que solo la última ejecución procese el bloque completo.

---

## 4. Seguridad Perimetral y Gestión de Secretos

1. **Aislamiento de puertos en local:** Todos los puertos expuestos en `docker-compose.yml` están enlazados exclusivamente a `127.0.0.1` (`localhost`), impidiendo accesos desde otros equipos en redes Wi-Fi públicas o universitarias.
2. **Cero secretos en el repositorio Git:**
   - Todas las claves (`POSTGRES_PASSWORD`, `REDIS_PASSWORD`, `EVOLUTION_API_KEY`, `N8N_ENCRYPTION_KEY`, `GEMINI_API_KEY`, `GOOGLE_SHEET_ID`) y números telefónicos reales viven únicamente en `.env`, protegido por `.gitignore`.
   - En los archivos `.json` de n8n se leen dinámicamente mediante `$env.*` (`N8N_BLOCK_ENV_ACCESS_IN_NODE=false`), manteniendo el repositorio 100% limpio y seguro.
3. **Autenticación reforzada:** Redis con contraseña, Evolution API con `AUTHENTICATION_API_KEY` (`AUTHENTICATION_EXPOSE_IN_FETCH_INSTANCES=false`), Google Sheets vía OAuth2 con consentimiento explícito, y uso estrictamente reactivo de WhatsApp (prohibido el envío masivo para prevenir bloqueos).

---

## 5. Comparativa de Costos (Local vs. Producción Beta en Railway)

| Entorno | Componentes | Costo Estimado Mensual |
| :--- | :--- | :---: |
| **Desarrollo y Pruebas Locales** | Docker Desktop (PC local) + Gemini Free Tier + Google Sheets | **$0.00 / S/ 0.00** |
| **Producción Beta 24/7 (Railway)** | Railway Hobby Plan (`n8n + Evolution API + PostgreSQL + Redis`: ~$7–$10 USD) + Gemini `gemini-4-hydrogen` Paid Tier (~$2–$5 USD para ~500 chats/mes) + Google Sheets ($0) | **$9.00 – $15.00 USD**<br>*(~S/ 31.32 – S/ 52.20)* |
