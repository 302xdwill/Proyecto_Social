# Arquitectura Técnica, Flujo del Agente IA y Plan de Trabajo en Equipo

**Proyecto:** Automatización de Atención al Cliente (Versión Beta) — **CETPRO CREAR**  
**Fecha de Planificación:** Lunes 21 de diciembre de 2026 *(Día 1 — Reunión con encargado y definición técnica)*  
**Equipo Ejecutor (UPeU — Ingeniería de Sistemas):**
* **William David Ortiz Mamani**
* **Nelson Jose Luque Mamani**
* **Pawel Armando Paricahua Adco**

---

## 1. Decisiones Técnicas Acordadas

| Componente | Herramienta Elegida | Detalle de Uso |
| :--- | :--- | :--- |
| **Orquestador** | **n8n Community Edition** | Flujos visuales sin costo de licencia. Desarrollo en **Docker local** y despliegue en **Railway**. |
| **Canal WhatsApp** | **Evolution API** *(Self-Hosted)* | Conexión por QR con webhooks en tiempo real. Pruebas iniciales con número personal del equipo *(con filtro lista blanca)* y posterior pase al número de pruebas/admisión del CETPRO. |
| **Motor / Agente IA** | **Google Gemini API (`gemini-4-hydrogen`)** | Configurado con `thinking_level: low` para respuestas rápidas, bajas alucinaciones y comprensión nativa de texto, audios e imágenes de WhatsApp. |
| **Base de Datos y Caché** | **PostgreSQL + Redis** *(en Docker / Railway)* | Necesarios para persistencia de sesión QR de Evolution API, historial/memoria de conversación de `n8n` y control de `modo_humano` / buffer de mensajes. |
| **Mini-CRM de Prospectos** | **Google Sheets** | Registro automático de interesados (nombre, teléfono, carrera de interés, fecha, estado) accesible para las secretarias. |
| **Cuenta Institucional** | **Correo Gmail dedicado del proyecto** | Centraliza API Key de Google AI Studio, Google Sheets, Google Drive y accesos de despliegue para entregarlo limpio a la institución al finalizar. |
| **Despliegue Producción Beta** | **Railway (Hobby Plan)** | Hosting en la nube con HTTPS automático (`$5 USD/mes` base + excedente según consumo, estimado realista con 4 servicios + Gemini Paid Tier: `~$9–$15 USD/mes` / `S/ 31.32–S/ 52.20`). |

---

## 2. Arquitectura del Sistema (Local → Producción Beta en Railway)

```mermaid
flowchart LR
    subgraph Desarrollo["1. Entorno Local (Pruebas S/ 0.00)"]
        WA_Test["WhatsApp Personal<br/>(Filtro Lista Blanca)"] <-->|"QR / Webhook"| Tunnel["Cloudflare Tunnel / ngrok<br/>(HTTPS Temporal)"]
        Tunnel <-->|"Docker Compose"| LocalStack["n8n Community + Evolution API<br/>+ PostgreSQL + Redis"]
    end

    subgraph Produccion["2. Producción Beta (Railway — 24/7 HTTPS)"]
        WA_Prod["WhatsApp Admisión CETPRO"] <-->|"QR / Webhook"| Evo["Evolution API"]
        Evo <-->|"Webhook / REST"| N8N["n8n Community"]
        N8N <-->|"Memoria / Estado"| PG["PostgreSQL + Redis"]
        N8N <-->|"API HTTPS"| Gemini["Google Gemini API<br/>(gemini-4-hydrogen | low)"]
        N8N -->|"Registrar Lead"| Sheets["Google Sheets<br/>(Mini-CRM Secretaría)"]
    end
```

---

## 3. Flujo Detallado del Agente IA en `n8n`

```mermaid
flowchart TD
    A["1. Postulante envía texto, audio o imagen por WhatsApp"] --> B["2. Evolution API dispara Webhook (messages.upsert) a n8n"]
    B --> C{"3. Filtros de Seguridad"}
    C -->|"Grupo (@g.us), estado o fuera de lista blanca (en pruebas)"| Z1["Ignorar evento"]
    C -->|"Secretaria respondió manual (fromMe=true) o Modo Humano activo"| Z2["Pausar bot para este número (12 h)"]
    C -->|"Mensaje válido de postulante"| D["4. Buffer (espera 3-5 s) + Manejo Multimodal (texto/audio/imagen)"]
    D --> E["5. Cargar últimos 8-10 turnos desde PostgreSQL"]
    E --> F["6. Agente IA: gemini-4-hydrogen (thinking: low) + Catálogo Oficial CETPRO"]
    F --> G{"7. Decisión del Agente"}
    G -->|"Responder consulta"| H["Enviar respuesta humanizada vía Evolution API (pausa 2-3 s)"]
    G -->|"Detecta interés / nombre y carrera"| I["Tool: guardar_prospecto en Google Sheets"]
    G -->|"Pide matrícula, envía pago o no existe el dato"| J["Tool: derivar_secretaria (activa Modo Humano + alerta)"]
    I --> H
    J --> H
    H --> K["8. Guardar turno en PostgreSQL"]
```

### Reglas críticas del flujo
1. **Filtro anti-bucle y lista blanca:** En pruebas con número personal, el nodo `IF` inicial **solo deja pasar los números de William, Pawel y Nelson** para evitar responder por error a contactos personales o grupos.
2. **Silencio automático ante atención humana:** Si una secretaria responde manualmente desde el teléfono (`fromMe: true` enviado desde el celular), el bot activa `modo_humano = true` durante 12 horas para ese número y no interrumpe.
3. **Cero invención de datos:** El *System Prompt* de `gemini-4-hydrogen` solo autoriza responder con el catálogo oficial cargado; si falta un precio o fecha, ejecuta `derivar_secretaria`.
4. **Uso estrictamente reactivo (Anti-baneo):** El bot solo contesta mensajes entrantes; **prohibido realizar envíos masivos salientes** con Evolution API.

---

## 4. Metodología de Trabajo en GitHub y Reparto de Roles

### Estrategia acordada: *Prototipado Individual → Comparación → Fusión Beta*
Cada integrante levantará el entorno local en su PC y construirá su versión de prueba en su propia rama para dominar todas las herramientas. Luego nos reuniremos para comparar enfoques y **unir lo mejor de cada prototipo** en la rama `beta`.

> **Recomendación técnica sobre `n8n` y Git:** Los flujos de `n8n` se exportan como archivos `.json` grandes que no se combinan bien automáticamente con `git merge`. Por ello:
> 1. Cada integrante guardará sus flujos experimentales dentro de su propia subcarpeta (`05_Automatizacion_y_Producto/experimentos/<nombre>/`) en su rama.
> 2. En la reunión de integración elegiremos la mejor base y copiaremos los mejores nodos/prompts hacia la carpeta oficial en la rama `beta`, antes de pasar a `main`.
> 3. **Nunca subir archivos `.env` ni API Keys reales a GitHub** (usar solo `.env.example`).

### Ramas del Repositorio
* `main` — Documentación oficial aprobada y versión estable final.
* `beta` — Rama de integración donde se unificará la versión Beta del equipo antes de pasar a `main`.
* `feat/william-ia` — Rama de trabajo individual de **William David Ortiz Mamani**.
* `feat/nelson-n8n` — Rama de trabajo individual de **Nelson Jose Luque Mamani**.
* `feat/pawel-qa` — Rama de trabajo individual de **Pawel Armando Paricahua Adco**.

### Roles y Especialización por Integrante

| Integrante | Rama Git | Foco Principal en la Beta | Responsabilidades en la Fusión |
| :--- | :--- | :--- | :--- |
| **William David Ortiz Mamani** | `feat/william-ia` | **Agente IA, Prompts y Marketing** | • Estructurar el catálogo oficial del CETPRO (carreras, costos, horarios, sedes).<br>• Diseñar el *System Prompt* de `gemini-4-hydrogen` (`low` thinking, tono institucional).<br>• Liderar el módulo de **IA en Marketing** para administrativos y coordinación con el encargado. |
| **Nelson Jose Luque Mamani** | `feat/nelson-n8n` | **Arquitectura Docker, n8n y Evolution API** | • Armar el `docker-compose.yml` (`n8n + Evolution API + PostgreSQL + Redis`).<br>• Configurar webhooks, descarga de audios/imágenes, memoria en Postgres y conexión con **Google Sheets**.<br>• Liderar el despliegue en **Railway**. |
| **Pawel Armando Paricahua Adco** | `feat/pawel-qa` | **Seguridad, QA y Control de Riesgos** | • Configurar el correo dedicado del proyecto, `.env`, seguridad de API Keys y 2FA.<br>• Implementar filtros de seguridad (`fromMe`, lista blanca, `modo_humano`, buffer anti-spam).<br>• Probar casos límite (audios largos, mensajes vacíos, intentos de engañar al bot) y liderar el módulo de **Ciberseguridad**. |

*(Para el taller de **Diseño Web con IA** para los alumnos de Operador de Computadoras, los 3 integrantes colaboran en las 3 sesiones de Planificación, Desarrollo y Despliegue).*

---

## 5. Flujo Diario de Trabajo en Git (Guía rápida para los 3)

```bash
# 1. Clonar el repositorio (solo la primera vez)
git clone https://github.com/302xdwill/Proyecto_Social.git
cd Proyecto_Social

# 2. Cambiar a tu rama asignada (ejemplo para Nelson)
git checkout feat/nelson-n8n

# 3. Antes de empezar a trabajar, traer cambios actualizados de main o beta
git pull origin main

# 4. Guardar y subir tus avances en tu rama (NUNCA subir .env ni claves)
git add .
git commit -m "Avance prototipo flujo n8n y Evolution API"
git push origin feat/nelson-n8n
```
