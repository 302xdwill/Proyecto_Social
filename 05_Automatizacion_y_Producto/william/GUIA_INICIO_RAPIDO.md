# Espacio de Trabajo Local — William David Ortiz Mamani (`feat/william-ia`)

Esta carpeta contiene tu entorno local y configuración base para construir tu prototipo del agente de WhatsApp de **CETPRO CREAR** (`n8n Community + Evolution API + PostgreSQL + Redis + gemini-4-hydrogen`).

## Contenido
* `docker-compose.yml` + `init-dbs.sql` + `.env.example` — Stack completo listo para levantar en Docker Desktop.
* `catalogo_cetpro_crear.md` — Base de conocimiento limpia extraída de `informes.docx` y los 9 brochures oficiales.
* `system_prompt_agente.md` — Prompt base anti-alucinaciones para `gemini-4-hydrogen`.

---

## Siguientes Pasos (En orden)

### Paso 1: Abrir Docker Desktop y preparar tu `.env`
1. Abre **Docker Desktop** desde el menú Inicio y espera a que indique *"Engine running"* en verde.
2. En esta carpeta (`05_Automatizacion_y_Producto/william/`), crea una copia de `.env.example` y llámala `.env`, cambiando las contraseñas/claves.

### Paso 2: Levantar todo el entorno en Docker
Abre PowerShell dentro de `05_Automatizacion_y_Producto/william/` y ejecuta:

```powershell
docker compose up -d
```

Verifica que los 4 contenedores estén activos:

```powershell
docker compose ps
```

Accesos locales:
* **n8n:** http://localhost:5678
* **Evolution API Manager / Docs:** http://localhost:8080/manager

### Paso 3: Conectar WhatsApp por QR en Evolution API (Modo Prueba Seguro)
1. En `http://localhost:8080/manager`, ingresa usando el `EVOLUTION_API_KEY` de tu `.env`.
2. Crea una instancia (ej. `cetpro-prueba`), escanea el código QR con tu WhatsApp de prueba.
3. En la configuración de **Webhook** de esa instancia:
   * URL del Webhook (red interna de Docker): `http://n8n:5678/webhook/whatsapp-cetpro` *(o `/webhook-test/whatsapp-cetpro` mientras estés depurando en n8n)*.
   * Evento activado: `MESSAGES_UPSERT`.

### Paso 4: Configurar credenciales antes de armar el flujo en `n8n`
1. **Google AI Studio (`aistudio.google.com`):** Crea tu API Key con el correo dedicado del proyecto.
2. **Google Sheets + Google Cloud:** Crea la hoja `Prospectos_CETPRO_Beta` con columnas `Fecha | Telefono | Nombre | Carrera_Interes | Estado | Modo_Humano` y habilita Google Sheets API (OAuth2 con callback `http://localhost:5678/rest/oauth2-credential/callback`).
3. **Filtro Lista Blanca inicial en `n8n`:** Como usarás un número personal para probar, agrega en el primer `IF` del flujo que solo responda a los números de William, Nelson y Pawel.

### Paso 5: Guardar tus flujos y subir a tu rama `feat/william-ia`
1. Exporta tu flujo desde `n8n` (`Download` -> archivo `.json`) y guárdalo dentro de esta misma carpeta (ej. `workflow_cetpro_william.json`).
2. Verifica con `git status` que no aparezca `.env`, y sube tus avances:
   ```powershell
   git add "05_Automatizacion_y_Producto/william/"
   git commit -m "Entorno Docker, catalogo limpio y prompt base de William"
   git push origin feat/william-ia
   ```
