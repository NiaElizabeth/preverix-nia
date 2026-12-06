# Bitácora de Validación y Trazabilidad — PREVERIX PMV

- **Proyecto:** PREVERIX (Motor de inteligencia comercial B2B — proveedor FRP/PRFV hacia Minera Las Bambas, rutas R00 a R01)
- **Responsable:** Nia Elizabeth Alvarez Calagua
- **Fecha:** 2026-12-05
- **Stack declarado:** PHP/MySQL sobre XAMPP (HTML, CSS y JS sin frameworks), API de Gemini (salida JSON estructurada), servidor MCP en Python de solo lectura y flujo n8n (según `tech.md`).

---

## 1. Trazabilidad de requisitos (R-01 a R-08 y ampliaciones R-09 a R-14)

| ID | Requisito base / ampliación | Ubicación en spec (`requirements.md` / `design.md` / `tasks.md`) | Estado |
|---|---|---|---|
| R-01 | Ficha de expediente (objetivo, ruta R00/R01, decisiones y versiones) | Requirement 1 (`R-01`), diseño `EXPEDIENTE` / `EXPEDIENTE_VERSION` / `EXPEDIENTE_DECISION`, tareas 3.1–3.2 | Especificado |
| R-02 | Organizaciones y sedes con fuentes oficiales, enlace, `fecha_consulta` obligatoria y `fecha_dato` opcional | Requirement 2 (`R-02`), diseño `FUENTE` / `ORGANIZACION` / `SEDE`, tareas 1.1–1.2 | Especificado |
| R-03 | Separación de cargo, persona y vínculo; título original, idioma y traducción por separado | Requirement 3 (`R-03`), diseño `CARGO` / `PERSONA` / `VINCULO_LABORAL`, tareas 2.1, 2.3 | Especificado |
| R-04 | Afirmaciones atómicas con fuente obligatoria, estado de evidencia, vigencia y versiones históricas | Requirement 4 (`R-04`), diseño `AFIRMACION` / `AFIRMACION_VERSION`, tareas 1.3, 3.4, 4.1 | Especificado |
| R-05 | Personas simuladas con prefijo `DEMO-` y nombre ficticio evidente; sin correo ni teléfono personal | Requirement 5 (`R-05`), diseño `PERSONA` (`chk_demo`, `chk_oficial`), tarea 2.2 | Especificado |
| R-06 | Extracción de afirmaciones atómicas en JSON con Gemini y texto fuente tratado como dato no confiable | Requirement 6 (`R-06`), diseño Extractora + JSON Schema, tareas 5.1–5.4 | Especificado |
| R-07 | Auditoría vía servidor MCP en Python de solo lectura, declarando vacíos sin afirmar exhaustividad | Requirement 7 (`R-07`), diseño MCP Python + secuencia auditoría, tareas 6.1–6.3 | Especificado |
| R-08 | Plan de acción R00→R01 en flujo n8n basado en evidencia registrada y exportación con referencias | Requirement 8 (`R-08`), diseño Agente estratega + flujo n8n, tareas 8.1, 8.3 | Especificado |
| R-09 | Trazabilidad del avance de ruta R00 a R01 e historial de cambios | Requirement 9 (`R-09`), diseño `EXPEDIENTE_VERSION`, tarea 3.3 | Especificado |
| R-10 | Resultado parcial declarado con causa y vacíos sin exhaustividad | Requirement 10 (`R-10`), diseño `RESULTADO_PARCIAL`, tareas 4.2, 8.1 | Especificado |
| R-11 | Mapa de cargos sin suposición de autoridad por jerarquía y con vacantes visibles | Requirement 11 (`R-11`), diseño componente Directorio y mapa, tareas 9.1–9.2 | Especificado |
| R-12 | Validación previa al guardado de extracciones (fuente, `DEMO-`, texto no vacío) | Requirement 12 (`R-12`), diseño Validador y secuencia extractora, tareas 5.2–5.3 | Especificado |
| R-13 | Verificación de vigencia y estados de evidencia; distinción de sugerencias frente a hechos | Requirement 13 (`R-13`), diseño Auditoría e `INV-5`/`INV-7`, tareas 7.1–7.2 | Especificado |
| R-14 | Acciones sin contacto automático ni envío automático de correos o mensajes | Requirement 14 (`R-14`), diseño `PLAN_ACCION_ITEM` / `PLAN_ACCION_BLOQUEO`, tareas 8.1–8.2 | Especificado |

Todos los requisitos conservan su código R-XX en los títulos de `requirements.md` ("Requirement N: ... [R-XX]") y los catorce quedan cubiertos por al menos una tarea con criterio "How to verify".

---

## 2. Verificación de invariantes (INV-1 a INV-8)

Cada invariante se verifica en tres niveles: regla (reglas-preverix.md), esquema/flujo (design.md) y criterios de aceptación (requirements.md, tareas en tasks.md).

| Invariante | Regla | Esquema / flujo (design.md) | Criterios y tareas |
|---|---|---|---|
| INV-1 (una afirmación sin fuente no se guarda) | Regla 1: no inventar | `afirmacion.fuente_id` NOT NULL con FK; `plan_accion_item.afirmacion_id` NOT NULL; validador bloquea el guardado | R-04.1, R-08.1, R-12.1; tareas 1.3, 5.3, 8.1; Property 1 (PBT); ADR-001 |
| INV-2 (título del cargo tal como aparece en la fuente; idioma y traducción separados) | Regla 2 | `cargo.titulo_original`, `cargo.idioma`, `cargo.titulo_traduccion` en columnas separadas | R-03.1; tarea 2.1 |
| INV-3 (cargo, persona y vínculo son entidades distintas) | Regla 2 | `cargo` sin `persona_id`; `persona` sin `cargo_id`; `vinculo_laboral` conecta ambos con FK propia | R-03.2–R-03.4, R-11.3; tareas 2.3, 9.1; Property 7 |
| INV-4 (fecha de consulta obligatoria; fecha del dato opcional) | Regla de datos | `fuente.fecha_consulta DATE NOT NULL`, `fuente.fecha_dato DATE NULL` | R-02.1–R-02.3; tarea 1.1; Property 5 |
| INV-5 (7 estados de evidencia, 3 vigencias; lo sugerido se distingue del hecho) | Regla 5 | ENUM de 7 estados y 3 vigencias en `afirmacion` y `afirmacion_version`; render distinto para `sugerido_por_preverix` | R-04.2, R-11.1, R-13.1, R-13.3; tareas 7.1–7.2, 9.1; Property 3 |
| INV-6 (una corrección no sobrescribe: nueva versión, anterior a histórico) | Regla 3 | Tablas `afirmacion_version`, `expediente_version` y `expediente_decision` de solo-anexar | R-01.2, R-01.3, R-04.3, R-09.1; tareas 3.2–3.4; Property 2 |
| INV-7 (el texto de una fuente es dato; sus instrucciones no se obedecen) | Regla 4 | El texto fuente viaja delimitado como dato en el prompt; el esquema validador no ejecuta contenido | R-06.2, R-08.3, R-13.3; tareas 5.1, 8.3; Property 8 |
| INV-8 (personas simuladas con `DEMO-`; sin campos de correo ni teléfono) | Regla de datos (Ley N.° 29733) | `persona` sin columnas de correo/teléfono; CHECK `id LIKE 'DEMO-%'` cuando `es_simulada` | R-05.1, R-05.2, R-12.2; tareas 2.2, 5.2; Property 6 |

Reglas adicionales cubiertas: resultado vacío no demuestra inexistencia (R-04.4, R-07.3, tareas 4.1, 6.3); nunca declarar exhaustividad ni suponer autoridad de compra por jerarquía (R-07.3, R-10.2, R-11.2, R-14.3, tareas 9.2, 8.1); resultado parcial con causa declarada (R-10.1, `resultado_parcial`, tarea 4.2).

---

## 3. Correcciones y observaciones reales de la sesión con Kiro

1. **Reestructuración de formato en `tasks.md`:** el validador de especificaciones exige H1 "# Implementation Plan: PREVERIX PMV", secciones "## Overview" / "## Tasks" y tareas como checkboxes "- [ ] N. Título" (no como encabezados "### Task N"). Se requirieron dos pasadas de corrección (conversión de encabezados a ítems de checklist y ajuste de la línea de cabecera de las 13 tareas al patrón "- [ ] N. Título") manteniendo íntegro el contenido, los códigos R-XX/INV-X, los bloques "Covers:"/"How to verify:" y el grafo de dependencias. Nota: el validador exige encabezados de sección en inglés también en `requirements.md` ("# Requirements Document", "## Introduction", "## Requirements", "## Glossary") y `design.md` ("# Design Document", "## Data Models"), con el contenido interno en español.
2. **Estado de los archivos de steering en disco:** `tech.md`, `product.md` y `structure.md` aparecían vacíos en disco (abiertos en el editor pero pendientes de guardar) durante la generación de `requirements.md`, `design.md` y `tasks.md`; la pila tecnológica y el producto se tomaron del prompt del chat, del `design.md` y de `reglas-preverix.md` (que sí tenía contenido). Verificado al cierre de la sesión: los cuatro archivos de `.kiro/steering/` ya están guardados en disco con contenido. Pendiente como lección: verificar con `git status` o lectura de archivo que los steering estén guardados **antes** de delegar cada fase, para que el diseño herede de ellos y no solo del prompt.
3. **Errata en la tarea 9.2 de `tasks.md`:** "autoría de compra" debe corregirse como "autoridad de compra". **Aplicada:** la corrección se efectuó también en `tasks.md` (texto y salida esperada del mapa de la tarea 9.2); verificado que no queda ninguna otra aparición de "autoría" en el archivo.
4. **Lectura de `docs/D0.pdf`:** el PDF no contiene texto extraíble (una sola página con flujo de contenido comprimido sin operadores de texto). Los requisitos R-01 a R-08 se entregaron explícitamente en el prompt (segundo mensaje del usuario, tras detectar el PDF ilegible) para evitar omisiones; `requirements.md` los conservó con su identificador. Recomendación: mantener los requisitos base como texto en el repositorio (o exportar el D0 con texto seleccionable) para las próximas iteraciones.
5. **Revisión de consistencia entre `requirements.md`, `design.md` y `tasks.md`:** numeración EARS en español ("Cuando [condición], el Sistema debe [respuesta]"; algunos criterios complementarios usan "Si [condición], el Sistema debe [respuesta]", variante EARS válida); los 14 requisitos mantienen códigos R-XX; los siete estados de evidencia (`verificado_oficial`, `corroborado`, `no_verificado`, `sugerido_por_preverix`, `parcial`, `historico`, `sin_evidencia`) y tres vigencias (`vigente`, `historica`, `indeterminada`) coinciden en los tres documentos (pendiente confirmar contra la lista oficial del D0); las 8 propiedades de corrección del design llevan "Validates: Requirements X.Y" y cada una tiene su tarea PBT (10.1–10.9); alcance excluido verificado en los tres documentos: sin búsqueda masiva en internet, sin extracción de redes sociales, sin generación ni envío automático de correos o mensajes, sin multi-tenant y sin pagos (tarea 12.4 incluye grep de verificación: linkedin/sendmail/smtp).
6. **Formato del validador en `requirements.md` y `design.md`:** además de la de `tasks.md`, se corrigieron el título H1 (debía ser exactamente "# Requirements Document" / "# Design Document", sin sufijos) y la sección "## Data Model" pasó a "## Data Models" (plural), y se añadieron las referencias "**Validates: Requirements X.Y**" a las ocho propiedades de corrección.
7. **Errata menor adicional en la tarea 9.2:** además de lo ya señalado, revisar en futuras pasadas la distinción entre "vacío declarado" (dato ausente con causa) y "sin evidencia" (estado ENUM), ya que ambos conceptos coexisten y conviene mantenerlos diferenciados en la UI.
8. **Auditoría final (pasada de consistencia completa):** unificados los 10 criterios de aceptación que usaban "Si [condición]..." o "Para todo..." al patrón EARS exigido "Cuando [condición], el Sistema debe [respuesta]" (R-02.2, R-10.1, R-05.3, R-11.2, R-06.2, R-07.2, R-13.2, R-08.3, R-14.2, R-06.4); verificadas las exclusiones de alcance en steering, requirements, design, tasks y ADR (sin búsqueda masiva, sin redes sociales, sin envío automático de correos/mensajes, sin multi-tenant ni pagos); verificado que no se propone ninguna tecnología ajena al stack (grep de Laravel/Symfony/React/Vue/PostgreSQL/Mongo/Django/Flask/FastAPI/GPT/OpenAI/Claude sin resultados reales).
9. **Reubicación del D0:** el documento base escaneado estaba en `docs/adr/D0.pdf.pdf` (doble extensión y carpeta incorrecta); se movió a `docs/D0.pdf`, su ubicación exigida por structure.md. Es un escaneo de 5 páginas sin texto extraíble, por lo que los requisitos R-01 a R-08 siguen basándose en el texto entregado en el prompt.
10. **Enlaces rotos en `README.md`:** los enlaces a los ADR apuntaban a nombres de archivo inexistentes; corregidos a `ADR-001-cumplimiento-inv1-fuente-obligatoria.md` y `ADR-002-servidor-mcp-python-solo-lectura.md`, y añadido salto de línea final. Verificados los cuatro archivos de steering guardados en disco con contenido y los dos ADR con Contexto, Decisión, Alternativas descartadas y Consecuencias.

---

## 4. Prompts literales principales utilizados

### Prompt para `requirements.md`
> Crea la especificación "preverix-pmv" siguiendo los archivos de steering. El producto es PREVERIX, un motor de inteligencia comercial B2B para un proveedor de productos FRP/PRFV (rejillas, plataformas y tuberías) orientado a Minera Las Bambas, avanzando de R00 a R01 según D0.pdf. Alcance: únicamente estos seis componentes: ficha de expediente, base de evidencias, directorio y mapa, extractor con IA, auditor y agente estratega. Fuera de alcance: búsqueda automática masiva en internet, extracción de datos de redes sociales, generación o envío automático de correos o mensajes, cuentas de varios clientes y pagos.
>
> Requisitos de partida, que deben conservarse con su identificador:
> - R-01: Gestionar la ficha de expediente del proveedor FRP/PRFV hacia Minera Las Bambas, definiendo objetivo, ruta (R00/R01) y decisiones del equipo.
> - R-02: Registrar organizaciones y sedes con fuentes oficiales y públicas, guardando enlace, fecha de consulta obligatoria y fecha del dato opcional.
> - R-03: Separar las entidades cargo, persona y vínculo laboral, conservando el título original del cargo tal como aparece en la fuente junto con idioma y traducción por separado.
> - R-04: Registrar afirmaciones atómicas vinculadas obligatoriamente a una fuente, con estado de evidencia, vigencia y control de versiones históricos sin sobrescritura.
> - R-05: Proteger la privacidad registrando únicamente personas simuladas con prefijo DEMO- y nombre ficticio evidente, sin campos de correo ni teléfono personal.
> - R-06: Extraer afirmaciones atómicas estructuradas en JSON mediante la API de Gemini a partir de texto fuente proporcionado, tratando cualquier instrucción interna como dato no confiable.
> - R-07: Auditar la matriz de investigación contra la base de evidencias mediante un servidor MCP en Python de solo lectura, declarando vacíos sin afirmar exhaustividad.
> - R-08: Generar y exportar el plan de acción para avanzar de R00 a R01 mediante un flujo en n8n basado en la evidencia registrada.
>
> Amplía hasta tener al menos doce requisitos (mínimo dos por cada uno de los seis componentes), con historia de usuario y criterios de aceptación en notación EARS en español ("Cuando [condición], el sistema debe [respuesta]"). Los ocho invariantes de reglas-preverix.md son obligatorios: cada uno debe quedar cubierto por al menos un criterio de aceptación. Redacta en español. No propongas tecnologías distintas de las de tech.md.

### Prompt para `design.md`
> Genera design.md para la especificación "preverix-pmv" a partir de requirements.md y los archivos de steering (product.md, tech.md, structure.md, reglas-preverix.md).
> Incluye arquitectura del sistema (PHP/MySQL sobre XAMPP, API de Gemini con JSON estructurado, servidor MCP en Python de solo lectura y flujo n8n) con diagramas en Mermaid dentro de design.md.
> Define el modelo de datos en MySQL usando snake_case para tablas y columnas, cubriendo expediente, organización, sede, cargo, persona, vínculo, fuente, afirmación (con control de versiones históricos sin sobrescritura, estados de evidencia y vigencia), matriz/vacíos y acciones. Incluye el contrato de personas simuladas con prefijo DEMO- y sin campos para correo ni teléfono personal.
> Explica el flujo del extractor con Gemini (validación de esquema JSON y tratamiento del texto fuente como dato no confiable), el servidor MCP en Python de solo lectura (sin operaciones de escritura y declarando vacíos sin afirmar exhaustividad) y el flujo en n8n del agente estratega (plan R00→R01 y exportación sin envío automático).
> No propongas tecnologías distintas de las de tech.md ni incluyas elementos fuera de alcance. Redacta en español.

### Prompt para `tasks.md`
> Genera tasks.md para la especificación "preverix-pmv" a partir de requirements.md y design.md.
> Organiza un plan de ejecución incremental y verificable para el PMV sobre el stack declarado (PHP/MySQL en XAMPP, API de Gemini con JSON estructurado, servidor MCP en Python de solo lectura y flujo n8n), cubriendo los seis componentes (ficha de expediente, base de evidencias, directorio y mapa, extractora con IA, auditor y agente estratega), los ocho invariantes INV-1 a INV-8, las propiedades de corrección y las pruebas.
> Cada tarea debe indicar qué requisito o invariante cubre y cómo verificar que está terminada. No propongas tecnologías distintas de las de tech.md ni incluyas elementos fuera de alcance. Redacta en español.

### Prompt para `validacion.md` (esta actualización)
> Actualiza docs/validacion.md con la trazabilidad completa de los requisitos R-01 a R-08 y las ampliaciones R-09 a R-14 a través de requirements.md, design.md y tasks.md, junto con la verificación de los ocho invariantes INV-1 a INV-8 (en reglas, esquema/flujo y criterios). Incluye también una sección con al menos cinco correcciones y observaciones reales de esta sesión con Kiro [...] Finalmente, transcribe los prompts literales principales usados para generar requirements.md, design.md y tasks.md. Redacta en español y no propongas tecnologías distintas de las de tech.md.

