# Prototipo Bot WhatsApp — CETPRO CREAR (Rama `feat/pawel-qa`)

Implementación local del bot de admisiones por WhatsApp con enfoque en **Seguridad, QA y Control de Riesgos**, usando **Docker Compose** (`PostgreSQL 16 + Redis 7 + Evolution API v2 + n8n Community Edition`), **AI Agent nativo de n8n** con **Google Gemini (`gemini-4-hydrogen`)** y **Google Sheets**.

---

## Estructura de esta Carpeta

```text
experimentos/pawel/
├── .env.example                          # Plantilla de variables (copiar a .env, NUNCA subir .env)
├── docker-compose.yml                    # Stack local completo (puertos atados solo a 127.0.0.1)
├── docx/                                 # Documentación técnica detallada del bot (arquitectura, flujos, IA, QA)
│   ├── 00_INDICE.md
│   ├── 01_Arquitectura_y_Stack_Tecnologico.md
│   ├── 02_Flujos_n8n_y_Logica_del_Agente.md
│   ├── 03_Modelos_IA_Prompts_y_Base_Conocimiento.md
│   └── 04_Guia_Instalacion_Operacion_y_Hallazgos_QA.md
├── postgres/
│   └── init.sql                          # Bases separadas (cetpro_bot, evolution, n8n) + tablas QA
├── scripts/
│   └── setup_evolution_instance.ps1      # Crea la instancia WhatsApp y configura Webhook hacia n8n
├── conocimiento/
│   ├── Catalogo_y_CRM_CETPRO_CREAR.xlsx  # Excel listo para Drive (hojas: Oferta_Academica + Prospectos)
│   ├── catalogo_cetpro_v0.1.md           # Catálogo borrador desde informes.docx ([POR CONFIRMAR])
│   ├── checklist_validacion_datos.md     # Preguntas para validar en el diagnóstico (22 dic)
│   └── system_prompt_bot.md              # System Prompt blindado (consumo dinámico desde Google Sheets)
├── workflows/
│   ├── subworkflow_guardar_prospecto.json    # Tool 1: Upsert deduplicado en Google Sheets
│   ├── subworkflow_derivar_secretaria.json   # Tool 2: Pausa Redis 12 h + Log Postgres + Alerta
│   └── bot_whatsapp_cetpro_pawel.json        # Flujo principal (Seguridad + Debounce + Multimodal + AI Agent)
└── qa/
    └── matriz_pruebas_qa_seguridad.md    # 18 casos de prueba QA & Seguridad + consultas SQL
```

---

## Guía Paso a Paso para Levantar y Probar en Local (S/ 0.00)

### Paso 1: Configurar `.env` y encender Docker Desktop
1. Abre **Docker Desktop** en Windows y espera a que muestre estado *Running*.
2. Desde PowerShell, entra a esta carpeta y crea tu `.env` local:
   ```powershell
   cd C:\Users\Jalea\Documents\U\VOLUNTARIADO\Proyecto_Social\05_Automatizacion_y_Producto\experimentos\pawel
   Copy-Item .env.example .env
   ```
3. Edita `.env` con tus claves seguras:
   - Genera contraseñas aleatorias para `POSTGRES_PASSWORD`, `REDIS_PASSWORD`, `EVOLUTION_API_KEY` y `N8N_ENCRYPTION_KEY`.
   - Mantén **`WHITELIST_ENABLED=true`** y coloca únicamente los números de prueba (`519XXXXXXXX`) de **Pawel, William y Nelson** en `WHITELIST_NUMBERS`.
   - Coloca tu `GEMINI_API_KEY` (obtenida en Google AI Studio) y tu `GOOGLE_SHEET_ID`.

### Paso 2: Levantar los 4 contenedores
```powershell
docker compose up -d
docker compose ps
```
Verifica que los 4 servicios estén en estado `Up` / `healthy`:
- **Evolution API:** `http://localhost:8080/manager`
- **n8n:** `http://localhost:5678`

### Paso 3: Crear la instancia de WhatsApp y Webhook automático
Ejecuta el script auxiliar (lee automáticamente tu `.env`):
```powershell
.\scripts\setup_evolution_instance.ps1
```
Luego abre `http://localhost:8080/manager`, ingresa tu `EVOLUTION_API_KEY` y escanea el código **QR** de la instancia `cetpro_crear_qa` con tu WhatsApp de pruebas.

### Paso 4: Subir el Excel a Google Drive (Catálogo Dinámico + Mini-CRM)
1. Sube [`conocimiento/Catalogo_y_CRM_CETPRO_CREAR.xlsx`](conocimiento/Catalogo_y_CRM_CETPRO_CREAR.xlsx) a tu **Google Drive**.
2. Ábrelo con **Google Sheets** y haz clic en **Archivo → Guardar como hoja de cálculo de Google** *(esto convierte el `.xlsx` a Google Sheet nativo para que n8n pueda leer y escribir en él)*.
3. Copia el **ID del documento** desde la URL (`https://docs.google.com/spreadsheets/d/ESTE_ES_EL_ID/edit`) y pégalo en `GOOGLE_SHEET_ID` dentro de tu `.env`.
4. Este mismo archivo ya incluye las 2 hojas que usa el bot:
   - **`Oferta_Academica`:** `id, carrera, costo, ingreso, salida, dias, inicio_clases, fin_clases, duracion, temarios, beneficios, tipo, estado` *(leída en vivo por el bot)*.
   - **`Prospectos`:** `telefono, nombre, carrera_interes, turno_preferido, estado, notas, ultima_actualizacion, canal` *(escrita automáticamente sin duplicados)*.

### Paso 5: Importar los Workflows en n8n (en este orden)
Abre `http://localhost:5678`, crea tu usuario local de n8n y configura primero **4 credenciales** en *Credentials*:
1. **Redis Local CETPRO:** Host `redis`, Port `6379`, Password *(tu `REDIS_PASSWORD`)*, Database `1` *(la DB 0 la usa Evolution API)*.
2. **Postgres CETPRO Bot:** Host `postgres`, Port `5432`, Database `cetpro_bot`, User `cetpro_admin`, Password *(tu `POSTGRES_PASSWORD`)*.
3. **Google Gemini API CETPRO:** Tu `GEMINI_API_KEY`.
4. **Google Sheets CETPRO:** OAuth2 conectado a la cuenta Google dueña de la hoja.

Luego importa los 3 JSON de `workflows/` **en este orden exacto**:
1. Importa `subworkflow_guardar_prospecto.json` → asigna la credencial de Google Sheets → **Guarda**.
2. Importa `subworkflow_derivar_secretaria.json` → asigna credenciales de Redis y Postgres → **Guarda**.
3. Importa `bot_whatsapp_cetpro_pawel.json`:
   - Asigna las credenciales de Redis, Postgres, Google Sheets (`Google Sheets — Leer Catálogo`) y Google Gemini en los nodos marcados.
   - En **Tool — `guardar_prospecto`**, selecciona el workflow importado en el paso 1.
   - En **Tool — `derivar_secretaria`**, selecciona el workflow importado en el paso 2.
   - **Guarda y Activa** el switch superior (*Active*).

### Paso 6: Ejecutar la Matriz de Pruebas QA
Sigue los 18 casos en [`qa/matriz_pruebas_qa_seguridad.md`](qa/matriz_pruebas_qa_seguridad.md) (empezando por **SEC-01 Lista Blanca** y **SEC-03/SEC-04 `fromMe`**) y registra los resultados antes de la reunión de fusión en `beta`.

---

## Notas de Seguridad y Migración a Railway
- En local todos los puertos están atados a `127.0.0.1` para evitar exposición en redes públicas/Wi-Fi.
- Redis separa la caché de Evolution API (**DB 0**) del estado del bot (**DB 1**).
- Al migrar a **Railway**, las únicas variables que cambian son las URLs internas/públicas (`EVOLUTION_SERVER_URL`, `WEBHOOK_URL`, `N8N_HOST`, `N8N_PROTOCOL=https`) y desactivar `WHITELIST_ENABLED=false` únicamente al conectar el número oficial de admisiones del CETPRO.
