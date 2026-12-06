# Validación y trazabilidad — PREVERIX PMV

- **Documento de autoridad:** [D0.pdf](D0.pdf)
- **Fecha de revisión:** 2026-12-05
- **Estado:** revisión documental; las tareas de implementación no se ejecutaron.

## Archivos revisados

- `README.md` y `.gitignore`.
- Los cuatro archivos de `.kiro/steering/`: `product.md`, `tech.md`, `structure.md` y `reglas-preverix.md`.
- Los tres documentos de `.kiro/specs/preverix-pmv/`: `requirements.md`, `design.md` y `tasks.md`.
- `docs/validacion.md` y los dos ADR de `docs/adr/`.
- `docs/D0.pdf`.

El D0 tiene cuatro páginas A4. El contenido se revisó mediante el texto asociado a los mapas de caracteres del PDF y la vista renderizada; no es correcto describirlo como un PDF de una sola página o afirmar que sus requisitos se conocían únicamente por un prompt. Se verificaron sus seis componentes, la matriz de nueve celdas, los ocho requisitos de la sección E y las decisiones de las secciones A–G.

## Requisitos originales y ampliaciones

Los identificadores R-01 a R-08 de `requirements.md` corresponden ahora a los ocho requisitos originales del D0. R-09 a R-14 son ampliaciones del equipo y se identifican explícitamente como tales en la introducción de requisitos.

| ID | Fuente y contenido preservado | Ubicación |
|---|---|---|
| R-01 | Rechazo de afirmación sin URL de fuente y registro del motivo | `requirements.md`, requisito 1; validación y persistencia en `design.md` y `tasks.md` |
| R-02 | Título literal del cargo separado de persona; autoridad no inferida | `requirements.md`, requisito 2; modelo de directorio |
| R-03 | Instrucciones dentro del texto fuente tratadas como datos no confiables | `requirements.md`, requisito 3; extractor |
| R-04 | Inferencia sin cita marcada como sugerencia, no como hecho ni evidencia válida para cerrar R00 | `requirements.md`, requisito 4; estados y presentación |
| R-05 | Corroboración solo a partir de orígenes independientes | `requirements.md`, requisito 5; la prueba está especificada, pero falta decidir cómo vincular y clasificar fuentes independientes en el modelo |
| R-06 | `fecha_dato` y `fecha_consulta` obligatorias y distintas | `requirements.md`, requisito 6; DDL, pruebas y tarea 1.1 en `design.md`/`tasks.md` |
| R-07 | Personas no publicadas con identificador DEMO- y bloqueo de contacto personal | `requirements.md`, requisito 7; regla de privacidad |
| R-08 | Auditoría de las nueve celdas de la matriz y listado de vacíos | `requirements.md`, requisito 8; diseño y tareas fijan la matriz de 3 niveles × 3 familias |
| R-09 | Ficha, decisiones e historial de ruta | Ampliación del equipo; requisito 9 |
| R-10 | Organizaciones/sedes, evidencia versionada y manejo de vacíos | Ampliación del equipo; requisito 10 |
| R-11 | Directorio tabular por nivel funcional, con cargos vacantes | Ampliación del equipo; requisito 11 |
| R-12 | Extracción Gemini y validación de JSON | Ampliación del equipo; requisito 12 |
| R-13 | MCP de solo lectura y control de integridad | Ampliación del equipo; requisito 13 |
| R-14 | Plan en n8n, exportación y acciones manuales | Ampliación del equipo; requisito 14 |

## Decisiones de D0 que se mantienen

- Las seis áreas del PMV son ficha de expediente, base de evidencias, directorio y mapa, extractor con IA, auditor y agente estratega.
- El expediente trata un único caso piloto; se excluyen multi-cliente y cuentas de usuario.
- Se almacenan URLs y fragmentos textuales verificables, no archivos PDF completos.
- El directorio es tabular y ordenado por nivel funcional; no se construye un grafo interactivo complejo.
- Un cargo pertinente o canal oficial con evidencia permite el hito R00; R01 se alcanza al recibir una primera RFQ formal, no al cerrar una venta.
- Los títulos discrepantes se registran como afirmaciones separadas; el texto fuente no cambia el mandato; una inferencia se muestra como sugerencia; las republicaciones no cuentan como fuentes independientes.
- Los datos de distintas sedes se asignan a la sede explícita o a «Corporativo / No especificado» cuando la fuente no permite determinarla.
- El auditor revisa las nueve celdas y declara los vacíos; no autocorrige la base ni declara exhaustividad.
- Se conservan las restricciones de privacidad y de no contactar a la empresa o a sus trabajadores en nombre del reto.

## Invariantes

La numeración INV-1 a INV-8 se conserva. Se corrigió INV-4 para hacer obligatorias y distintas `fecha_dato` y `fecha_consulta`; el DDL y la prueba de propiedades también las exigen.

| Invariante | Cobertura documental prevista | Observación de revisión |
|---|---|---|
| INV-1 | Fuente obligatoria en `requirements.md` R-01 y validadores/DDL/tareas | El modelo vincula cada afirmación a una fuente registrada y cada acción a las afirmaciones que la respaldan |
| INV-2 | Título original e idioma/traducción separados | Compatible con R-02 |
| INV-3 | Cargo, persona y vínculo separados | Mantener entidades independientes |
| INV-4 | Dos fechas distintas y obligatorias | El DDL, el ejemplo de captura y la prueba documentada exigen ambas fechas |
| INV-5 | Estados de evidencia y vigencia; sugerencias distintas de hechos | El D0 exige que una sugerencia no cuente para cerrar R00 |
| INV-6 | Versiones históricas sin sobrescritura | Se conserva como regla del proyecto |
| INV-7 | Contenido fuente no confiable | Se conserva en extractor y estratega |
| INV-8 | Personas DEMO- cuando no están publicadas; sin datos de contacto personal | No autoriza correos, teléfonos ni contacto con terceros |

## Contradicciones corregidas y pendientes

### Corregidas en esta revisión

1. Se sustituyó la codificación dañada en `README.md`.
2. Se reasignó el contenido de R-01 a R-08 para que coincida con los requisitos originales de la sección E del D0; las extensiones se mantienen separadas como R-09 a R-14.
3. Se corrigió la bitácora heredada: el D0 consta de cuatro páginas, no una ni cinco; el contenido del D0 sí se pudo revisar.
4. Se eliminó de la bitácora la afirmación de que los requisitos originales se basaban exclusivamente en prompts previos.
5. Se hizo obligatoria `fecha_dato` junto con `fecha_consulta` en INV-4, el DDL y las pruebas documentadas.
6. Se alinearon los nombres de tablas del plan con el modelo del diseño y se corrigió la referencia del ADR-001 a la tabla `accion`.
7. Se incorporaron en los criterios la transición R00→R01, el umbral D0 de 24 meses y el mínimo de dos afirmaciones para que un cargo sea accionable.
8. Se añadió el vínculo `accion_afirmacion` al modelo, de modo que un paso pueda conservar las afirmaciones exigidas por el criterio de acción mínima.
9. Se completó la tabla de las nueve celdas y se corrigieron referencias de requisitos de los contratos de auditoría y estrategia.
10. Se dejó explícito que no se ejecutaron tareas de implementación.

### Requieren decisión humana o ajuste documental posterior

1. **Transición R00 → R01:** D0 condiciona el avance a un cargo/canal «Confirmado por el cliente» y vigente con evidencia. El proyecto prohíbe el contacto en nombre del reto y sus siete estados no contienen literalmente «Confirmado por el cliente». El equipo debe definir cómo representar esa confirmación sin contactar a terceros ni falsear un estado.
2. **Vigencia temporal:** D0 fija 24 meses como umbral y menciona «Vigencia pendiente» para fuentes antiguas o sin fecha; a la vez exige `fecha_dato` y `fecha_consulta`. El criterio ahora conserva la etiqueta de D0, pero el equipo debe decidir cómo mapearla a los tres estados internos y qué hacer con registros históricos sin fecha.
3. **Independencia de fuentes:** el modelo debe demostrar que dos fuentes corroborantes tienen orígenes distintos y no son republicaciones. El DDL de `afirmacion` aún vincula una sola `fuente_id`; falta acordar y documentar la relación entre afirmaciones equivalentes y el criterio de independencia.
4. **Nombres públicos:** steering permite personas nombradas en fuentes oficiales, mientras que R-07 impone DEMO- a quienes no estén publicadas. Se debe conservar esa distinción sin incorporar datos de contacto; no se presume autorización adicional.
5. **Herramientas MCP:** ADR-002 enumera cuatro herramientas, `design.md` propone cinco e incluye `consultar_directorio`; `tasks.md` deja pendiente la lista definitiva. Las tareas MCP quedan condicionadas a que el equipo elija y documente un único contrato.
6. **Exportación:** D0 solicita reporte PDF y vista web. Confirmar el mecanismo dentro del stack permitido antes de implementarlo.
7. **Celdas críticas:** D0 condiciona la notificación de vacíos a que la celda sea crítica tras la búsqueda planificada; confirmar cuáles celdas de la matriz reciben esa clasificación si el documento no las identifica individualmente.

## Elementos no verificados

- No se ejecutó código, base de datos, llamadas a Gemini, servidor MCP ni flujo n8n; este repositorio contiene documentos, no una implementación del PMV.
- No se verificaron los umbrales de vigencia ni el estado de «Confirmado por el cliente» contra datos reales.
- No se ejecutó el cálculo del umbral de 24 meses ni se definió su correspondencia con los estados internos de vigencia.
- No se verificó la independencia de fuentes con un conjunto real de URLs.
- No se pudo asignar criticidad a celdas con evidencia del D0; la clasificación queda pendiente de confirmación del equipo.
- No se ejecutaron pruebas ni se validó que el DDL sea ejecutable.

