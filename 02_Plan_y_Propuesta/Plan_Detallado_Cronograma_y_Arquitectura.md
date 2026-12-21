# Plan Detallado, Cronograma y Arquitectura Tecnológica — CETPRO CREAR

**Proyecto:** Fortalecimiento Digital, Marketing con IA, Ciberseguridad y Automatización de Atención al Cliente  
**Institución Beneficiaria:** CETPRO CREAR — Director: **Fredy Yanqui Charca**  
**Universidad:** Universidad Peruana Unión *(Ingeniería de Sistemas)*  
**Equipo Ejecutor:** William David Ortiz Mamani, Pawel Armando Paricahua Adco y Nelson Jose Luque Mamani  
**Fecha de Inicio:** Lunes 21 de diciembre de 2026  

---

## 1. Actualización de Estimación de Horas (36 Horas Cronológicas)

Debido a la incorporación de la **implementación técnica Beta de automatización de atención al cliente** (integración de WhatsApp Business + n8n + API de Gemini + registro de prospectos) y del **taller práctico de Diseño Web con IA** para alumnos de *Operador de Computadoras*, se establece una estimación detallada de **36 horas cronológicas**.

| Bloque | Horas | Justificación |
| :--- | :---: | :--- |
| **Diagnóstico, coordinación y levantamiento de información** | **3 h** | Reunión con Dirección/Gerencia, recopilación de brochures, costos, horarios de carreras y definición de flujos de atención. |
| **Ingeniería e implementación Beta (Automatización WhatsApp)** | **11.5 h** | Configuración de Meta/WhatsApp Cloud API, servidor/instancia n8n, prompt engineering con API de Gemini, memoria de chat, base de prospectos y pruebas de estrés. |
| **Preparación de material didáctico** | **6 h** | Guías de Marketing con IA, Manual de Ciberseguridad y material práctico de Diseño Web con IA para estudiantes. |
| **Capacitación al Personal Administrativo** | **4 h** | 4 sesiones de 1 h *(propuesta tentativa: **6:00 p. m. – 7:00 p. m.** — Marketing con IA, Ciberseguridad y manejo del flujo automatizado/CRM)*. |
| **Despliegue Beta y marcha blanca en oficina** | **4 h** | Monitoreo en vivo con clientes reales, ajuste de respuestas de la IA y soporte en puesto de trabajo. |
| **Capacitación a Alumnos (*Operador de Computadoras*)** | **4.5 h** | 3 sesiones prácticas de **1.5 h (1 hora y media)** c/u según el ciclo de vida web: **Planificación, Desarrollo y Despliegue** *(horario por confirmar con Gerencia)*. |
| **Evaluación, entrega formal e informe final** | **3 h** | Encuestas de satisfacción, entrega de accesos/manuales, acta de cierre e informe final. |
| **TOTAL ESTIMADO** | **36 h** | |

---

## 2. Cronograma Detallado de Actividades (Inicio: Lunes 21 de diciembre de 2026)

> **Nota:** Se excluyen los feriados del **25 de diciembre** (Navidad) y **1 de enero** (Año Nuevo). Las fechas de sesiones con personal y alumnos quedan sujetas a confirmación final con Dirección y Gerencia.

| Fecha               | Fase                                                                    | Actividad Detallada                                                                                                                                                                                           |   Horas   | Responsable(s)          |
| :------------------ | :---------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | :-------: | :---------------------- |
| **Lun 21 dic 2026** | **Fase 1: Inicio y Diagnóstico**                                        | Entrega/firma de Carta de Presentación. Reunión con Dirección y Gerencia para validar horarios, número de WhatsApp para la Beta y catálogo oficial de carreras (costos, duración, inicio de clases).          |  **2 h**  | Todo el equipo          |
| **Mar 22 dic 2026** | **Fase 1: Diagnóstico Técnico**                                         | Auditoría básica de cuentas digitales (Facebook, WhatsApp Business, correos) y levantamiento de preguntas frecuentes de admisión.                                                                             |  **1 h**  | Pawel / William         |
| **Mié 23 dic 2026** | **Fase 2: Arquitectura Beta**                                           | Creación de correo dedicado y cuentas/accesos (Google AI Studio para API de Gemini, Google Sheets y entorno local en Docker con n8n + Evolution API + Postgres + Redis).                        |  **3 h**  | Nelson / William        |
| **Jue 24 dic 2026** | **Fase 2: Material Didáctico**                                          | Elaboración de la *Guía de Marketing Educativo con IA* (prompts por carrera) y *Manual de Ciberseguridad*.                                                                                                    |  **3 h**  | William / Pawel         |
| **Lun 28 dic 2026** | **Fase 2: Desarrollo Flujo n8n**                                        | Prototipos locales en n8n: recepción webhook Evolution API -> filtros/buffer -> memoria Postgres -> respuesta con `gemini-4-hydrogen` -> registro de prospecto en Google Sheets.                               |  **5 h**  | Todo el equipo          |
| **Mar 29 dic 2026** | **Fase 2: Integración y Material Web**                                  | Comparación e integración de mejoras en la rama `beta`, derivación a secretaria (`modo_humano`) y preparación de guías del taller *Diseño Web con IA* para alumnos.                                             |  **3 h**  | Todo el equipo          |
| **Mié 30 dic 2026** | **Fase 2: Ajuste Final y Despliegue Railway**                           | Pulido de prompts del bot (tono institucional, prevención de alucinaciones), pruebas QA/seguridad y despliegue Beta en **Railway**.                                                                           | **3.5 h** | Nelson / Pawel          |
| **Lun 04 ene 2027** | **Fase 3: Capacitación Personal (S1)** *(Propuesta 6:00–7:00 p. m.)*    | *IA en Marketing I:* Creación de copys para Facebook/TikTok, calendario de contenidos y respuestas rápidas por carrera.                                                                                       |  **1 h**  | William                 |
| **Mar 05 ene 2027** | **Fase 3: Capacitación Personal (S2)** *(Propuesta 6:00–7:00 p. m.)*    | *IA en Marketing II:* Diseño de flyers con Canva/IA y guiones + edición de video corto para Reels/TikTok.                                                                                                     |  **1 h**  | William                 |
| **Mié 06 ene 2027** | **Fase 3: Capacitación Personal (S3)** *(Propuesta 6:00–7:00 p. m.)*    | *Ciberseguridad y Buenas Prácticas:* 2FA, contraseñas, detección de phishing/Yape falso, privacidad al usar IA y backups.                                                                                     |  **1 h**  | Pawel                   |
| **Jue 07 ene 2027** | **Fase 3: Capacitación Personal (S4)** *(Propuesta 6:00–7:00 p. m.)*    | *Operación del Bot Beta:* Cómo revisar prospectos registrados, pausar el bot para atención humana y actualizar info de campañas.                                                                              |  **1 h**  | Nelson                  |
| **Vie 08 ene 2027** | **Fase 4: Marcha Blanca Beta**                                          | Activación controlada en oficina y acompañamiento directo al personal resolviendo casos reales.                                                                                                               |  **4 h**  | Todo el equipo          |
| **Lun 11 ene 2027** | **Fase 5: Taller Alumnos (S1 — Planificación)** *(Horario por definir)* | *Ciclo de Vida Web — Planificación:* Definición de objetivo y público, estructura de secciones, boceto/wireframe y prompts estratégicos con IA.                                                               | **1.5 h** | Todo el equipo          |
| **Mar 12 ene 2027** | **Fase 5: Taller Alumnos (S2 — Desarrollo)** *(Horario por definir)*    | *Ciclo de Vida Web — Desarrollo:* Generación y ajuste de HTML/CSS asistido por IA, diseño responsivo, imágenes con Canva/IA y formulario.                                                                     | **1.5 h** | Todo el equipo          |
| **Mié 13 ene 2027** | **Fase 5: Taller Alumnos (S3 — Despliegue)** *(Horario por definir)*    | *Ciclo de Vida Web — Despliegue:* Pruebas en PC/celular, optimización y seguridad básica, publicación gratuita en vivo (GitHub Pages / Netlify) y presentación final.                                         | **1.5 h** | Todo el equipo          |
| **Jue 14 ene 2027** | **Fase 6: Cierre y Evaluación**                                         | Aplicación de encuestas, entrega de manuales, credenciales documentadas e informe final a Dirección.                                                                                                          |  **3 h**  | Todo el equipo          |
| **TOTAL**           |                                                                         |                                                                                                                                                                                                               | **36 h**  |                         |

---

## 3. Arquitectura Tecnológica — Automatización de Atención al Cliente (Beta)

### 3.1 Stack Principal Seleccionado (Acordado el 21 de diciembre de 2026)

1. **Canal de Mensajería — Evolution API (WhatsApp vía QR con Webhooks):**
   * Permite conectar WhatsApp directamente con `n8n` mediante Webhooks en tiempo real sin costo de licencia de software ni cobro por mensaje.
   * **Protocolo de seguridad:** Desarrollo inicial con número personal del equipo bajo filtro de *lista blanca*, y pase a producción Beta en un número dedicado de admisiones bajo uso **estrictamente reactivo** (sin envíos masivos para evitar bloqueos).

2. **Motor de Automatización — n8n Community Edition:**
   * Encargado de recibir los eventos de Evolution API, aplicar filtros de seguridad (`fromMe`, `modo_humano`), gestionar el historial, invocar a la IA y registrar prospectos.
   * **Despliegue:** Desarrollo local gratuito en **Docker** (+ Cloudflare Tunnel/ngrok en pruebas) y despliegue Beta 24/7 en **Railway**.

3. **Motor de Inteligencia Artificial — Google Gemini API (`gemini-4-hydrogen`):**
   * **Modelo seleccionado:** **`gemini-4-hydrogen`** configurado con `thinking_level: low` *(reduce en más de 5x las respuestas inventadas frente a modelos previos al señalar cuando falta contexto, y procesa texto, notas de voz e imágenes de WhatsApp de forma nativa)*.
   * Configurado con un *System Prompt* estricto basado en el catálogo oficial del CETPRO CREAR y derivación automática a secretaría cuando falte información o el cliente desee matricularse.

4. **Almacenamiento, Memoria y Seguridad:**
   * **Registro de Prospectos (Mini-CRM):** **Google Sheets** conectado nativamente a `n8n` para visualización en tiempo real por secretaría.
   * **Base de Datos y Caché:** **PostgreSQL + Redis** dentro del mismo entorno Docker/Railway (persistencia de sesión de Evolution API, memoria de conversación en `n8n` y bandera de pausa `modo_humano`).
   * **Cuenta Institucional y Seguridad:** Correo Gmail dedicado para centralizar API Keys, Drive y Sheets; credenciales almacenadas en variables de entorno (`.env`, excluidas de GitHub) y 2FA activado.

---

## 4. Desglose Estimado de Costos — Versión Beta (Precios Oficiales y Conversión a Soles)

Con la arquitectura definitiva (**n8n Community + Evolution API + PostgreSQL/Redis en Railway + `gemini-4-hydrogen` + Google Sheets**), se presentan los costos vigentes según páginas oficiales y su conversión referencial a **Soles peruanos (PEN)**.

> **Tipo de cambio referencial utilizado (diciembre 2026 — SUNAT / BCRP / mercado):**  
> **1 USD = S/ 3.48 PEN**  
> *(Nota: Los bancos peruanos pueden aplicar ligeras variaciones por tipo de cambio de tarjeta y comisiones/impuestos por consumo digital internacional).*

| Componente | Plan Oficial y Tarifa Vigente | Costo Mensual (USD) | Conversión (PEN) | Notas de Facturación |
| :--- | :--- | :---: | :---: | :--- |
| **Orquestador (n8n)** | **n8n Community Edition** (Self-Hosted) | **$0.00** | **S/ 0.00** | Open Source; flujos y ejecuciones ilimitadas. |
| **Canal WhatsApp** | **Evolution API** (Self-Hosted en Docker) | **$0.00** | **S/ 0.00** | Sin cobro por mensaje ni licencia mensual. |
| **Base de Datos / Caché** | **PostgreSQL + Redis** (contenedores en Railway) | **$0.00** *(licencia)* | **S/ 0.00** | Su consumo de CPU/RAM se descuenta dentro del plan de Railway. |
| **Servidor / Hosting** | **Railway — Hobby Plan** *(tarifa oficial: $5.00/mes base con $5 de crédito incluido; excedente medido por segundo según RAM/CPU)* | **$5.00 – $10.00** | **S/ 17.40 – S/ 34.80** | Pago mensual sin contrato anual. Con 4 contenedores 24/7 (`n8n + Evolution + Postgres + Redis`), el uso real suele ubicarse entre **$7 y $10 USD/mes** (`S/ 24.36 – S/ 34.80`). |
| **IA (Google Gemini API)** | **`gemini-4-hydrogen`** *(Standard)*:<br>• **Free Tier:** $0.00 *(con límites de tasa)*<br>• **Paid Tier:** $1.50 / 1M tokens entrada y $7.50 / 1M tokens salida | **$0.00 – $5.00** | **S/ 0.00 – S/ 17.40** | Pruebas locales a **S/ 0.00** en Free Tier. En Paid Tier (`thinking: low` + caché implícito), un volumen Beta (~500 chats/mes) se cubre holgadamente dentro de $2–$5 USD/mes con privacidad de datos garantizada. |
| **Mini-CRM** | **Google Sheets** | **$0.00** | **S/ 0.00** | Incluido en el correo Gmail dedicado del proyecto. |
| **TOTAL MENSUAL BETA** | **Escenario Mínimo** *(Gemini Free + uso base Railway)*<br>**Escenario Beta Realista** *(Railway 4 servicios + Gemini Paid)* | **$5.00 / mes**<br>**$9.00 – $15.00 / mes** | **S/ 17.40 / mes**<br>**S/ 31.32 – S/ 52.20 / mes** | *(Nota: En etapa de desarrollo local en PC el costo es **S/ 0.00**).* |

> **Nota sobre otras herramientas del proyecto:** Para las capacitaciones de **Marketing con IA**, **Ciberseguridad** y **Diseño Web con IA**, se utilizarán plataformas con planes gratuitos funcionales (Canva, CapCut, Google Gemini, GitHub Pages / Netlify, generadores web con IA) sin costos adicionales obligatorios para la institución.

---

## 5. Propuesta de Capacitación a Alumnos — *Operador de Computadoras* (Ciclo de Vida Web)

* **Tema:** *Diseño y Publicación de Páginas Web Modernas con Inteligencia Artificial*
* **Público:** Estudiantes de la especialidad de **Operador de Computadoras**
* **Horario:** *Por confirmar con Gerencia*
* **Duración:** **3 sesiones prácticas de 1 hora y media (1.5 h) cada una** (**4.5 horas totales**), organizadas según las etapas del ciclo de vida web: **Planificación → Desarrollo → Despliegue**.

| Sesión / Etapa | Duración | Temas y Actividades Prácticas | Herramientas Sugeridas (Plan Gratuito) |
| :--- | :---: | :--- | :--- |
| **Sesión 1: Planificación** | **1.5 h** | • Introducción al ciclo de vida de un sitio web.<br>• Definición del propósito del proyecto (portafolio personal o página para negocio/emprendimiento).<br>• Arquitectura de información y secciones clave (*Hero*, servicios, beneficios, testimonios, llamado a la acción).<br>• Boceto rápido (*wireframe*) y creación de textos persuasivos + mapa del sitio mediante ingeniería de prompts con IA.<br>• Generación del primer prototipo conceptual con IA. | Google Gemini / ChatGPT / Canva (pizarra/boceto) |
| **Sesión 2: Desarrollo** | **1.5 h** | • Generación y comprensión de estructura HTML/CSS moderna asistida por IA (usando asistentes de código/UI).<br>• Personalización de marca: paleta de colores, tipografías e imágenes/banners creados u optimizados con IA.<br>• Adaptabilidad móvil (*Diseño Responsivo* para celular y PC).<br>• Integración funcional: botón directo a WhatsApp, enlaces a redes sociales, mapa de ubicación y formulario de contacto. | v0 / Bolt / Gemini + Editor (VS Code) + Canva IA + Formspree / Google Forms |
| **Sesión 3: Despliegue** | **1.5 h** | • Pruebas funcionales: revisión de enlaces, botones, carga en móvil/PC y buenas prácticas básicas de seguridad web (no exponer datos sensibles, HTTPS).<br>• Optimización básica antes de publicar (título de pestaña, descripción SEO básica e ícono *favicon*).<br>• Publicación gratuita en internet paso a paso y obtención de enlace público.<br>• Validación final y presentación rápida de las páginas publicadas por los estudiantes. | GitHub Pages / Netlify Drop |
