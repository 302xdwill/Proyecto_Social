# Documentación Técnica del Bot de WhatsApp — CETPRO CREAR

**Rama de desarrollo:** `feat/pawel-qa`  
**Responsable (Seguridad, QA y Control de Riesgos):** Pawel Armando Paricahua Adco  
**Equipo del Proyecto (UPeU — Ingeniería de Sistemas):** William David Ortiz Mamani, Nelson Jose Luque Mamani y Pawel Armando Paricahua Adco  
**Institución Beneficiaria:** CETPRO CREAR  
**Estado del Prototipo:** Funcional y verificado en pruebas reales de WhatsApp (22 de diciembre de 2026)

---

## Índice de Documentación (`docx/`)

| Documento | Contenido Principal |
| :--- | :--- |
| **[01 — Arquitectura y Stack Tecnológico](01_Arquitectura_y_Stack_Tecnologico.md)** | Diagrama de infraestructura local (Docker) y despliegue a Railway, versiones exactas de contenedores (`v2.3.8`, Postgres 16, Redis 7, n8n), aislamiento de redes/puertos, esquemas de bases de datos, estructura de llaves Redis y costos. |
| **[02 — Flujos n8n y Lógica del Agente](02_Flujos_n8n_y_Logica_del_Agente.md)** | Explicación detallada nodo por nodo de los 3 workflows (48 nodos totales), filtros de seguridad (`@lid`, lista blanca, anti-bucle `fromMe`), buffer anti-ráfaga en Redis, procesamiento multimodal (audio/imagen), lectura en vivo de Google Sheets y sub-workflows Tools. |
| **[03 — Modelos de IA, Prompts y Base de Conocimiento](03_Modelos_IA_Prompts_y_Base_Conocimiento.md)** | Especificación de `gemini-4-hydrogen`, análisis técnico del comportamiento de `thinking_level` en n8n vs API Interactions, ingeniería del *System Prompt* blindado (cero alucinaciones y anti-*prompt injection*) y diseño del Excel dinámico en Google Drive (`Oferta_Academica` + `Prospectos`). |
| **[04 — Guía de Instalación, Operación y Hallazgos QA](04_Guia_Instalacion_Operacion_y_Hallazgos_QA.md)** | Manual reproducible paso a paso para levantar el entorno desde cero, bitácora real de los 8 incidentes técnicos descubiertos y resueltos durante las pruebas en vivo, comandos operativos diarios y checklist de migración a Railway. |

---

## Archivos del Prototipo Relacionados

- **Infraestructura:** [`../docker-compose.yml`](../docker-compose.yml), [`../.env.example`](../.env.example), [`../postgres/init.sql`](../postgres/init.sql), [`../scripts/setup_evolution_instance.ps1`](../scripts/setup_evolution_instance.ps1)
- **Conocimiento y Excel Drive:** [`../conocimiento/Catalogo_y_CRM_CETPRO_CREAR.xlsx`](../conocimiento/Catalogo_y_CRM_CETPRO_CREAR.xlsx), [`../conocimiento/catalogo_cetpro_v0.1.md`](../conocimiento/catalogo_cetpro_v0.1.md), [`../conocimiento/checklist_validacion_datos.md`](../conocimiento/checklist_validacion_datos.md), [`../conocimiento/system_prompt_bot.md`](../conocimiento/system_prompt_bot.md)
- **Workflows n8n:** [`../workflows/bot_whatsapp_cetpro_pawel.json`](../workflows/bot_whatsapp_cetpro_pawel.json), [`../workflows/subworkflow_guardar_prospecto.json`](../workflows/subworkflow_guardar_prospecto.json), [`../workflows/subworkflow_derivar_secretaria.json`](../workflows/subworkflow_derivar_secretaria.json)
- **Pruebas QA:** [`../qa/matriz_pruebas_qa_seguridad.md`](../qa/matriz_pruebas_qa_seguridad.md)
