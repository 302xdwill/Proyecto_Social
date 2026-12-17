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

| Fecha               | Fase                                                          | Actividad Detallada                                                                                                                                                                                  |   Horas   | Responsable(s)          |
| :------------------ | :------------------------------------------------------------ | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :-------: | :---------------------- |
| **Lun 21 dic 2026** | **Fase 1: Inicio y Diagnóstico**                              | Entrega/firma de Carta de Presentación. Reunión con Dirección y Gerencia para validar horarios, número de WhatsApp para la Beta y catálogo oficial de carreras (costos, duración, inicio de clases). |  **2 h**  | Todo el equipo          |
| **Mar 22 dic 2026** | **Fase 1: Diagnóstico Técnico**                               | Auditoría básica de cuentas digitales (Facebook, WhatsApp Business, correos) y levantamiento de preguntas frecuentes de admisión.                                                                    |  **1 h**  | Pawel / William         |
| **Mié 23 dic 2026** | **Fase 2: Arquitectura Beta**                                 | Creación de cuentas/accesos (Google Cloud / AI Studio para API de Gemini, Meta for Developers para WhatsApp Cloud API, instancia n8n y hoja de registro).                                            |  **3 h**  | Nelson / William        |
| **Jue 24 dic 2026** | **Fase 2: Material Didáctico**                                | Elaboración de la *Guía de Marketing Educativo con IA* (prompts por carrera) y *Manual de Ciberseguridad*.                                                                                           |  **3 h**  | William / Pawel         |
| **Lun 28 dic 2026** | **Fase 2: Desarrollo Flujo n8n**                              | Construcción del flujo en n8n: recepción de webhook WhatsApp -> consulta de catálogo del CETPRO -> memoria de conversación -> respuesta con API de Gemini -> registro de prospecto en Google Sheets/Supabase. |  **5 h**  | Nelson / Todo el equipo |
| **Mar 29 dic 2026** | **Fase 2: Pruebas y Material Web**                            | Pruebas de conversación, manejo de derivación a secretaria humana y preparación de guías del taller *Diseño Web con IA* para alumnos.                                                                |  **3 h**  | Todo el equipo          |
| **Mié 30 dic 2026** | **Fase 2: Ajuste Final Beta**                                 | Pulido de prompts del bot (tono institucional, prevención de alucinaciones/datos falsos) y pruebas de seguridad de credenciales.                                                                     | **3.5 h** | Nelson / Pawel          |
| **Lun 04 ene 2027** | **Fase 3: Capacitación Personal (S1)** *(Propuesta 6:00–7:00 p. m.)* | *IA en Marketing I:* Creación de copys para Facebook/TikTok, calendario de contenidos y respuestas rápidas por carrera. | **1 h** | William |
| **Mar 05 ene 2027** | **Fase 3: Capacitación Personal (S2)** *(Propuesta 6:00–7:00 p. m.)* | *IA en Marketing II:* Diseño de flyers con Canva/IA y guiones + edición de video corto para Reels/TikTok. | **1 h** | William |
| **Mié 06 ene 2027** | **Fase 3: Capacitación Personal (S3)** *(Propuesta 6:00–7:00 p. m.)* | *Ciberseguridad y Buenas Prácticas:* 2FA, contraseñas, detección de phishing/Yape falso, privacidad al usar IA y backups. | **1 h** | Pawel |
| **Jue 07 ene 2027** | **Fase 3: Capacitación Personal (S4)** *(Propuesta 6:00–7:00 p. m.)* | *Operación del Bot Beta:* Cómo revisar prospectos registrados, pausar el bot para atención humana y actualizar info de campañas. | **1 h** | Nelson |
| **Vie 08 ene 2027** | **Fase 4: Marcha Blanca Beta** | Activación controlada en oficina y acompañamiento directo al personal resolviendo casos reales. | **4 h** | Todo el equipo |
| **Lun 11 ene 2027** | **Fase 5: Taller Alumnos (S1 — Planificación)** *(Horario por definir)* | *Ciclo de Vida Web — Planificación:* Definición de objetivo y público, estructura de secciones, boceto/wireframe y prompts estratégicos con IA. | **1.5 h** | Todo el equipo |
| **Mar 12 ene 2027** | **Fase 5: Taller Alumnos (S2 — Desarrollo)** *(Horario por definir)* | *Ciclo de Vida Web — Desarrollo:* Generación y ajuste de HTML/CSS asistido por IA, diseño responsivo, imágenes con Canva/IA e integración de botón WhatsApp y formulario. | **1.5 h** | Todo el equipo |
| **Mié 13 ene 2027** | **Fase 5: Taller Alumnos (S3 — Despliegue)** *(Horario por definir)* | *Ciclo de Vida Web — Despliegue:* Pruebas en PC/celular, optimización y seguridad básica, publicación gratuita en vivo (GitHub Pages / Netlify) y presentación final. | **1.5 h** | Todo el equipo |
| **Jue 14 ene 2027** | **Fase 6: Cierre y Evaluación** | Aplicación de encuestas, entrega de manuales, credenciales documentadas e informe final a Dirección. | **3 h** | Todo el equipo |
| **TOTAL** | | | **36 h** | |

---

## 3. Arquitectura Tecnológica — Automatización de Atención al Cliente (Beta)

### 3.1 Stack Principal Seleccionado y Recomendaciones

1. **Canal de Mensajería — WhatsApp Business Platform (Cloud API oficial de Meta):**
   * **Aclaración técnica importante:** La aplicación gratuita *WhatsApp Business App* instalada en un celular no ofrece conexión oficial directa para automatización con n8n. Para evitar riesgos de bloqueo del número institucional, se recomienda conectar el número mediante la **WhatsApp Cloud API oficial** desde *Meta Business Suite*.
   * *(Nota: Durante pruebas de desarrollo se puede usar un número de prueba gratuito de Meta; para producción Beta se recomienda usar un número dedicado o el número comercial bajo los lineamientos oficiales de Meta).*

2. **Motor de Automatización — n8n:**
   * Encargado de recibir los mensajes entrantes (*Webhook*), consultar el contexto del usuario, invocar a la IA, guardar el prospecto y devolver la respuesta por WhatsApp.
   * **Opciones de despliegue:**
     * *Opción recomendada (económica para Beta):* **n8n Community Edition (Self-Hosted)** en **Railway** o un **VPS económico** (ejecuciones ilimitadas).
     * *Opción administrada (cero mantenimiento):* **n8n Cloud Starter** (2,500 ejecuciones/mes).

3. **Motor de Inteligencia Artificial — Google Gemini API:**
   * **Modelo recomendado para el Chatbot Beta:**
     * **`gemini-3.5-flash-lite`** *(ideal para chatbots de atención al cliente por su altísima velocidad y costo mínimo)*.
     * Alternativas de mayor capacidad de razonamiento si se requiere manejar consultas complejas: **`gemini-3.8-flash`** o **`gemini-4-hydrogen`**.
   * Configurado con un *System Prompt* estricto que solo responda con información oficial del CETPRO CREAR (carreras, sedes, horarios, requisitos, precios autorizados) y derive a una secretaria humana ante dudas específicas o envío de pagos.

4. **Tecnologías Complementarias Recomendadas:**
   * **Registro de Prospectos (Mini-CRM):** **Google Sheets** conectado nativamente a n8n *(permite que las secretarias vean en tiempo real nombre, teléfono, carrera de interés, fecha y estado del interesado sin aprender un sistema complejo)*.
   * **Memoria de Conversación:** **Supabase (PostgreSQL)** o **Redis** en plan gratuito para que el bot recuerde los últimos mensajes de cada postulante y no repita preguntas.
   * **Seguridad del Sistema:** Almacenamiento encriptado de API Keys en credenciales de n8n, autenticación en dos pasos (2FA) en Meta Business y Google Cloud, y regla de **no solicitar ni procesar datos sensibles/bancarios dentro del prompt de la IA**.

---

## 4. Desglose Estimado de Costos — Versión Beta (Mensual)

Considerando que Dirección manifestó disposición para cubrir el costo de las herramientas en fase Beta, se presentan **dos alternativas** claras y transparentes *(precios referenciales en USD según tarifas vigentes)*:

### Alternativa A: Beta Económica Self-Hosted *(Recomendada)*

| Componente | Servicio / Plan | Costo Estimado | Notas |
| :--- | :--- | :---: | :--- |
| **Orquestador (n8n)** | n8n Community Edition (Open Source) | **$0.00 / mes** | Sin límite de flujos ni ejecuciones. |
| **Servidor / Hosting** | Railway (Hobby Plan) o VPS básico (ej. Hostinger KVM 1 promo) | **$5.00 – $6.50 / mes** | Railway incluye $5 de crédito mensual; VPS KVM 1 requiere pago anual para tarifa promocional (~$9.99–$11.99 en renovación). |
| **IA (Gemini API)** | `gemini-3.5-flash-lite` ($0.30 / 1M tokens entrada, $2.50 / 1M salida) o `gemini-4-hydrogen` (Free Tier limitado / Paid Tier) | **$0.00 – $3.00 / mes** | Pruebas iniciales en *Free Tier* ($0). En producción Beta (200–500 chats/mes), el consumo suele ser menor a $3 USD. |
| **WhatsApp Cloud API** | Meta WhatsApp Business Platform (Perú `+51`) | **$0.00 – $2.00 / mes** | **Mensajes entrantes: gratis.** **Primeros 1,000 mensajes de servicio/mes (respuestas dentro de 24 h): GRATIS.** Mensajes extra de servicio/utilidad: $0.0300 USD c/u; marketing: $0.0703 USD c/u. |
| **Base de Datos / CRM** | Google Sheets + Supabase (Free Tier) | **$0.00 / mes** | Suficiente para miles de registros de prospectos. |
| **TOTAL BETA (Alt. A)** | | **~$5.00 – $11.50 USD / mes** | *(Sujeto a tipo de cambio vigente a soles)* |

### Alternativa B: Beta Administrada en la Nube *(Sin gestión de servidor)*

| Componente | Servicio / Plan | Costo Estimado | Notas |
| :--- | :--- | :---: | :--- |
| **Orquestador + Hosting** | **n8n Cloud Starter** | **€24 / mes** *(~$26 USD/mes)* | Incluye 2,500 ejecuciones/mes y hosting oficial. *(€20/mes si se paga anual)*. |
| **IA (Gemini API)** | `gemini-3.5-flash-lite` | **$0.00 – $3.00 / mes** | Igual que Alternativa A. |
| **WhatsApp Cloud API** | Meta WhatsApp Business Platform | **$0.00 – $2.00 / mes** | Primeros 1,000 mensajes de servicio/mes gratis. |
| **Base de Datos / CRM** | Google Sheets + Supabase Free Tier | **$0.00 / mes** | |
| **TOTAL BETA (Alt. B)** | | **~$26.00 – $31.00 USD / mes** | *(Sujeto a tipo de cambio vigente a soles)* |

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
