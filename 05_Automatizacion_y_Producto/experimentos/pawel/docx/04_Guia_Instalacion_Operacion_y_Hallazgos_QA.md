# 04 — Guía de Instalación, Operación y Bitácora de Hallazgos QA

## 1. Guía de Instalación y Despliegue Local desde Cero (Windows)

### Prerrequisitos
- **Docker Desktop** instalado y en ejecución (*Engine running*).
- **PowerShell 5.1+** y **Git**.
- Cuenta Google (idealmente correo dedicado del proyecto) con acceso a **Google Drive**, **Google Cloud Console** y **Google AI Studio**.

### Paso 1: Preparar la Hoja de Google Sheets (Catálogo + Mini-CRM)
1. Subir [`../conocimiento/Catalogo_y_CRM_CETPRO_CREAR.xlsx`](../conocimiento/Catalogo_y_CRM_CETPRO_CREAR.xlsx) a **Google Drive**.
2. Abrirlo con Google Sheets y hacer clic en **Archivo → Guardar como hoja de cálculo de Google** *(paso obligatorio: la API de Google Sheets requiere un Sheet nativo de ~44 caracteres en su ID, no el archivo `.xlsx` original de 33 caracteres)*.
3. Copiar el ID desde la URL: `https://docs.google.com/spreadsheets/d/<GOOGLE_SHEET_ID>/edit`.

### Paso 2: Configurar Variables de Entorno (`.env`)
```powershell
cd C:\Users\Jalea\Documents\U\VOLUNTARIADO\Proyecto_Social\05_Automatizacion_y_Producto\experimentos\pawel
Copy-Item .env.example .env
```
Editar `.env` (nunca subir a Git):
- Asignar contraseñas seguras aleatorias a `POSTGRES_PASSWORD`, `REDIS_PASSWORD`, `EVOLUTION_API_KEY` y `N8N_ENCRYPTION_KEY`.
- Pegar `GEMINI_API_KEY` (desde Google AI Studio) y `GOOGLE_SHEET_ID` (del Paso 1).
- En pruebas con número personal: mantener **`WHITELIST_ENABLED=true`** y colocar únicamente los números autorizados (`519XXXXXXXX`) en `WHITELIST_NUMBERS`.
- Para pruebas rápidas continuas sin bloqueo de 12 h: `HUMAN_PAUSE_ENABLED=false` y `HUMAN_MODE_TTL_SECONDS=1` *(en producción restaurar a `true` y `43200`)*.

### Paso 3: Levantar Contenedores y Conectar WhatsApp
```powershell
docker compose up -d
docker compose ps
.\scripts\setup_evolution_instance.ps1
```
1. Verificar que `cetpro_postgres` y `cetpro_redis` aparezcan `healthy`, y `cetpro_evolution_api` + `cetpro_n8n` estén `Up`.
2. Abrir `http://localhost:8080/manager`, autenticarse con `EVOLUTION_API_KEY` y escanear el **QR** de la instancia `cetpro_crear_qa` desde WhatsApp → *Dispositivos vinculados*.

### Paso 4: Configurar Credenciales en n8n (`http://localhost:5678`)
Crear las 4 credenciales en **Credentials → Add Credential**:
1. **Redis (`Redis Local CETPRO`):** Host `redis`, Port `6379`, **User vacío**, Database Number `1`, Password = `REDIS_PASSWORD`, SSL desactivado.
2. **Postgres (`Postgres CETPRO Bot`):** Host `postgres`, Port `5432` *(puerto interno Docker, no 5435)*, Database `cetpro_bot`, User `cetpro_admin`, Password = `POSTGRES_PASSWORD`, SSL `Disable`.
3. **Google Gemini (PaLM) Api (`Google Gemini API CETPRO`):** API Key = `GEMINI_API_KEY`.
4. **Google Sheets OAuth2 API (`Google Sheets CETPRO`):**
   - En Google Cloud Console habilitar **Google Sheets API** y **Google Drive API**.
   - En **Google Auth Platform → Público (Audience) → Usuarios de prueba**, agregar el correo Gmail del proyecto *(evita `Error 403: access_denied`)*.
   - Crear cliente OAuth *Aplicación web* con Redirect URI `http://localhost:5678/rest/oauth2-credential/callback`.
   - Pegar Client ID + Client Secret en n8n y completar **Sign in with Google**.

### Paso 5: Importar y Publicar los 3 Flujos (Orden Obligatorio)
1. Importar [`../workflows/subworkflow_guardar_prospecto.json`](../workflows/subworkflow_guardar_prospecto.json) → asignar credencial Google Sheets → **Save**.
2. Importar [`../workflows/subworkflow_derivar_secretaria.json`](../workflows/subworkflow_derivar_secretaria.json) → asignar credenciales Redis y Postgres → **Save**.
3. Importar [`../workflows/bot_whatsapp_cetpro_pawel.json`](../workflows/bot_whatsapp_cetpro_pawel.json) → asignar las 4 credenciales → vincular ambos sub-workflows en los nodos **Tool — `guardar_prospecto`** y **Tool — `derivar_secretaria`** → **Save** → hacer clic en **`Publish`** hasta que figure en verde (**`● Published`**).

---

## 2. Operación Diaria (Encendido y Apagado Limpio)

- **Apagar al terminar la jornada (conserva BD, flujos y sesión QR):**
  ```powershell
  docker compose stop
  ```
- **Encender al día siguiente:** Abrir Docker Desktop y ejecutar:
  ```powershell
  docker compose start
  ```
- **Recargar n8n tras editar `.env` (por ejemplo al cambiar `WHITELIST_NUMBERS`):**
  ```powershell
  docker compose up -d n8n
  ```
- **Limpiar pausas de prueba en Redis (solo DB 1, sin afectar Evolution API en DB 0):**
  ```powershell
  docker exec cetpro_redis redis-cli -a "<REDIS_PASSWORD>" -n 1 FLUSHDB
  ```

---

## 3. Bitácora Real de Hallazgos e Incidentes QA Resueltos (21–22 dic 2026)

Documentación de los 8 problemas reales descubiertos durante la implementación y validación en vivo, junto con su solución definitiva (insumo directo para la integración en `beta` y el informe final):

| # | Incidente Observado | Causa Raíz Identificada | Solución Aplicada |
| :---: | :--- | :--- | :--- |
| **1** | `bind: Intento de acceso a un socket no permitido` en puerto `5432` al levantar Docker. | Puertos `5432` y `5433` ocupados por instancias locales de PostgreSQL en Windows. | Se mapeó el puerto externo a `127.0.0.1:5435:5432` (`POSTGRES_HOST_PORT`), manteniendo `postgres:5432` en la red interna Docker. |
| **2** | Error de conexión en credencial Redis de n8n. | Se colocó texto en el campo `User` (Redis usa auth solo por password) y puerto distinto a `6379`. | `User` vacío, Host `redis`, Port `6379`, Database `1`. |
| **3** | `Error 403: access_denied` en Google OAuth2 y archivo `.xlsx` con ID de 33 caracteres. | App OAuth en modo prueba sin correo en *Test Users*, y archivo en Drive aún sin convertir a Google Sheet nativo. | Se añadió el correo en *Test Users* y se convirtió el Excel con *Guardar como hoja de cálculo de Google* (ID de 44 caracteres). |
| **4** | El flujo en n8n se quedaba cargando indefinidamente al presionar *Execute*. | El botón *Execute* solo escucha `/webhook-test/...`, mientras Evolution API envía al webhook de producción `/webhook/...`. Además, cambios guardados sin confirmar **`Publish`** quedaban en borrador (`🟡 Publish`). | Se utilizó **`Publish`** (`● Published`) y monitoreo desde la pestaña **Executions**. |
| **5** | Mensajes reales de contactos bloqueados en lista blanca y sin respuesta tras pruebas con un solo teléfono. | (a) WhatsApp 2026 envía `remoteJid` en formato `...@lid` con el número real en `remoteJidAlt`; (b) escribir desde el mismo celular conectado llega como `fromMe: true` activando la pausa de 12 h. | Se actualizó el filtro para priorizar `remoteJidAlt`, se añadió espera de 2 s anti-*race condition* en `bot_msg:<id>`, y se creó el toggle `HUMAN_PAUSE_ENABLED` para pruebas. |
| **6** | Evolution API `v2.3.7` (dic 2025) solo entregaba mensajes al reiniciar y perdía mensajes en vivo; `webhookBase64` quedaba en `false`. | Versión antigua de Baileys incompatible con sesiones 2026 de WhatsApp, y parámetro renombrado en la API de webhooks (`base64: true`). | Actualización a **`evoapicloud/evolution-api:v2.3.8`** (nov 2026) y corrección de `setup_evolution_instance.ps1` (`base64: true`, `byEvents: false`). Recepción en vivo verificada al instante. |
| **7** | `HTTP 400 Bad Request` en `Evolution API — Enviar Respuesta` con `text: ""` (vacío). | En n8n v3.6.8, `LmChatGoogleGemini` tiene `supportsThinkingBudget: false`, corriendo `gemini-4-hydrogen` en `thinking_level: high`; los tokens de pensamiento agotaban `maxOutputTokens: 1024`. | Se elevó `maxOutputTokens` a **`8192`** y se añadió un mensaje de respaldo anti-texto-vacío en el nodo de envío. El bot respondió en vivo correctamente por WhatsApp. |
| **8** | Contenedores detenidos tras cerrar la sesión de terminal si Docker Desktop se lanzaba desde subproceso. | Windows cierra procesos hijos ligados a sesiones de terminal temporales. | Iniciar siempre **Docker Desktop** desde el Menú Inicio de Windows antes de operar con `docker compose`. |

---

## 4. Checklist para Pase a Producción Beta en Railway

Antes de desplegar en Railway y conectar el número dedicado de admisiones del CETPRO CREAR:

- [ ] Validar y limpiar todos los campos `[POR CONFIRMAR]` en `Oferta_Academica` (Google Sheets) con Dirección/Secretaría.
- [ ] Completar los 18 casos de [`../qa/matriz_pruebas_qa_seguridad.md`](../qa/matriz_pruebas_qa_seguridad.md) (incluyendo audio, imagen de comprobante Yape y *prompt injection*).
- [ ] Configurar las variables en Railway con HTTPS: `EVOLUTION_SERVER_URL`, `WEBHOOK_URL`, `N8N_HOST`, `N8N_PROTOCOL=https`.
- [ ] Activar protecciones de producción en `.env` / Railway:
  - `HUMAN_PAUSE_ENABLED=true`
  - `HUMAN_MODE_TTL_SECONDS=43200` (12 horas)
  - `WHITELIST_ENABLED=false` *(solo cuando esté conectado el número oficial de admisiones, nunca en número personal)*.
  - `SECRETARY_ALERT_NUMBER=<número oficial de secretaría>`
- [ ] Cambiar la API Key de Gemini al correo dedicado del proyecto (Paid Tier con límite de presupuesto mensual configurado).
