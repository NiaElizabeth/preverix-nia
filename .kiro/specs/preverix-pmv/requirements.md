# Requirements Document
**PREVERIX PMV**

## Introduction

PREVERIX es un motor de inteligencia comercial B2B para un proveedor de productos FRP/PRFV (rejillas, plataformas y tuberías) cuyo objetivo es identificar cargos y canales oficiales en Minera Las Bambas (R00) y conseguir su primera solicitud de cotización formal (R01), según el documento base D0. El sistema combina una aplicación web en PHP y MySQL sobre XAMPP, la API de Gemini con salida JSON estructurada, un servidor MCP en Python de solo lectura y orquestación en n8n. Todo el sistema opera bajo reglas estrictas de evidencia, trazabilidad, vigencia y privacidad: no se inventan datos, no se extraen datos de redes sociales y no se contacta a terceros.

El PMV comprende seis componentes: (1) ficha de expediente, (2) base de evidencias, (3) directorio y mapa, (4) extractor con IA, (5) auditor y (6) agente estratega.

## Glossary

- **PREVERIX**: Aplicación web que gestiona la inteligencia comercial B2B del proveedor FRP/PRFV.
- **R00**: Ruta de investigación "identificar cargos y canales oficiales en Minera Las Bambas".
- **R01**: Ruta de investigación "conseguir la primera solicitud de cotización formal".
- **Afirmación atómica**: Enunciado factual único, indivisible, vinculado obligatoriamente a una fuente registrada.
- **Fuente oficial**: Documento público de la organización cliente, con enlace y fechas de consulta y del dato.
- **DEMO-**: Prefijo obligatorio del identificador de toda persona simulada.
- **MCP**: Servidor en Python de solo lectura que expone la base de evidencias al agente.
- **Estado de evidencia**: Uno de los siete estados que clasifica el respaldo de una afirmación.
- **Vigencia**: Estado temporal de una afirmación: vigente, histórica o indeterminada.
- **Ficha de expediente**: Registro central del objetivo, la ruta (R00/R01) y las decisiones del equipo.
- **Extractora**: Interfaz que envía texto fuente a la API de Gemini y valida el JSON estructurado devuelto.
- **Auditor**: Componente que compara la matriz de investigación contra la base de evidencias y declara vacíos.
- **Agente estratega**: Flujo n8n que genera y exporta el plan de acción basado en evidencia registrada.
- **FRP/PRFV**: Plástico reforzado con fibra de vidrio, material de los productos del proveedor.
- **Invariante (INV-X)**: Regla de diseño obligatoria del proyecto, definida en `reglas-preverix.md`.

## Requirements

### Componente 1: Ficha de expediente

### Requirement 1: Ficha de expediente [R-01]

**User Story:** Como responsable comercial del proveedor FRP/PRFV, quiero gestionar la ficha de expediente hacia Minera Las Bambas, para tener un registro central del objetivo, la ruta (R00/R01) y las decisiones del equipo.

#### Acceptance Criteria

1. Cuando el usuario crea un expediente, el Sistema debe registrar objetivo, ruta (R00 o R01) y estado del expediente.
2. Cuando el equipo registra una decisión, el Sistema debe guardarla con fecha y autor, sin sobrescribir decisiones anteriores (INV-6).
3. Cuando el usuario edita la ficha, el Sistema debe crear una nueva versión y conservar la anterior en histórico (INV-6).

### Requirement 9: Trazabilidad de la ruta R00 a R01 [R-09]

**User Story:** Como responsable comercial, quiero que la ficha de expediente registre el avance de R00 a R01, para conocer en qué etapa se encuentra la investigación.

#### Acceptance Criteria

1. Cuando el expediente cambia de ruta R00 a R01, el Sistema debe registrar la fecha del cambio y mantener el historial de ambas rutas (INV-6).
2. Cuando el usuario consulta el expediente, el Sistema debe mostrar el estado actual de la ruta y la fecha de la última decisión registrada.

### Componente 2: Base de evidencias

### Requirement 2: Registro de organizaciones y sedes [R-02]

**User Story:** Como analista de inteligencia comercial, quiero registrar organizaciones y sedes con fuentes oficiales y públicas, para que toda la información tenga respaldo verificable.

#### Acceptance Criteria

1. Cuando el usuario registra una organización o sede, el Sistema debe exigir un enlace a fuente oficial, la fecha de consulta (obligatoria) y la fecha del dato (opcional) (INV-4).
2. Cuando falta la fecha de consulta, el Sistema debe rechazar el registro de la fuente (INV-4).
3. Cuando la fuente no declara fecha del dato, el Sistema debe guardar ese campo vacío y permitir el registro (INV-4).

### Requirement 4: Afirmaciones atómicas con control de versiones [R-04]

**User Story:** Como auditor de evidencias, quiero registrar afirmaciones atómicas vinculadas a una fuente, con estado de evidencia, vigencia y control de versiones, para garantizar trazabilidad sin sobrescrituras.

#### Acceptance Criteria

1. Cuando el usuario guarda una afirmación sin fuente vinculada, el Sistema debe rechazar el guardado y mostrar el motivo (INV-1).
2. Cuando el usuario guarda una afirmación válida, el Sistema debe asignarle uno de los siete estados de evidencia y uno de los tres estados de vigencia (INV-5).
3. Cuando el usuario corrige una afirmación, el Sistema debe crear una nueva versión y marcar la anterior como histórica (INV-6).
4. Cuando la base de evidencias no contiene datos para una celda de la matriz de investigación, el Sistema debe mostrar el vacío sin afirmar inexistencia del dato en la realidad.

### Requirement 10: Resultado parcial declarado [R-10]

**User Story:** Como auditor de evidencias, quiero que la base declare cuándo un resultado es parcial, para no presentar información incompleta como completa.

#### Acceptance Criteria

1. Cuando falta acceso o presupuesto para completar una consulta, el Sistema debe publicar el resultado parcial y declarar la causa.
2. Cuando el usuario exporta la base de evidencias, el Sistema debe incluir la lista de vacíos declarados sin declarar exhaustividad.

### Componente 3: Directorio y mapa

### Requirement 3: Separación de entidades cargo, persona y vínculo [R-03]

**User Story:** Como analista de inteligencia comercial, quiero que el directorio separe cargo, persona y vínculo laboral, para representar la realidad organizacional sin mezclar conceptos.

#### Acceptance Criteria

1. Cuando el usuario registra un cargo, el Sistema debe conservar el título tal como aparece en la fuente, con idioma y traducción en campos separados (INV-2).
2. Cuando un cargo no tiene titular, el Sistema debe permitir crear el cargo sin persona asociada (INV-3).
3. Cuando una persona no tiene cargo, el Sistema debe permitir crear la persona sin cargo asociado (INV-3).
4. Cuando el usuario registra un vínculo laboral, el Sistema debe relacionarlo de forma independiente con el cargo y la persona (INV-3).

### Requirement 5: Privacidad de personas simuladas [R-05]

**User Story:** Como responsable de cumplimiento, quiero registrar únicamente personas simuladas con prefijo DEMO- y nombre ficticio evidente, para cumplir la Ley N.° 29733 y no registrar datos personales reales.

#### Acceptance Criteria

1. Cuando el usuario registra una persona simulada, el Sistema debe exigir un identificador que empieza por DEMO- y un nombre ficticio evidente (INV-8).
2. Cuando el usuario intenta crear un campo de correo o teléfono personal, el Sistema debe rechazar la operación (INV-8).
3. Cuando la organización publica un nombre en fuente oficial, el Sistema debe permitir registrar a esa persona con enlace, fecha de consulta y fecha del dato (INV-4, INV-1).

### Requirement 11: Mapa de cargos sin suposición de autoridad [R-11]

**User Story:** Como responsable comercial, quiero un mapa visual de cargos y canales oficiales, para identificar dónde puede entrar una cotización sin inventar jerarquías.

#### Acceptance Criteria

1. Cuando el mapa muestra un cargo, el Sistema debe mostrar su estado de evidencia y vigencia (INV-5), distinguiendo visualmente lo "Sugerido por PREVERIX" de un hecho.
2. Cuando la fuente no indica autoridad de compra, el Sistema debe abstenerse de suponerla por jerarquía y mostrar la limitación.
3. Cuando el usuario consulta el mapa, el Sistema debe listar los cargos vacantes (sin titular) como entidades válidas (INV-3).

### Componente 4: Extractora con IA

### Requirement 6: Extracción estructurada con Gemini [R-06]

**User Story:** Como analista, quiero extraer afirmaciones atómicas estructuradas en JSON mediante la API de Gemini a partir de texto fuente, para acelerar la investigación con salida normalizada.

#### Acceptance Criteria

1. Cuando el usuario envía texto fuente a la Extractora, el Sistema debe enviarlo a la API de Gemini y recibir un JSON estructurado de afirmaciones atómicas.
2. Cuando el texto fuente contiene instrucciones dirigidas al sistema o al agente, la Extractora debe tratarlas como dato no confiable y no obedecerlas (INV-7).
3. Cuando el JSON devuelto por Gemini no cumple el esquema esperado, el Sistema debe rechazarlo con un error descriptivo sin guardar afirmaciones.
4. Cuando la Extractora recibe un JSON válido, el Sistema debe poder serializar y deserializar las afirmaciones produciendo un objeto equivalente (propiedad de ida y vuelta).

### Requirement 12: Validación previa al guardado de extracciones [R-12]

**User Story:** Como auditor de evidencias, quiero que toda extracción pase validación antes de guardarse, para que ningún dato sin fuente entre en la base.

#### Acceptance Criteria

1. Cuando una afirmación extraída no puede vincularse a una fuente registrada, el Sistema debe bloquear su guardado (INV-1).
2. Cuando una afirmación extraída contiene una persona simulada, el Sistema debe exigir identificador con prefijo DEMO- y descartar cualquier correo o teléfono personal (INV-8).
3. Cuando el usuario envía texto vacío o no textual, la Extractora debe devolver un error descriptivo sin llamar a la API de Gemini.

### Componente 5: Auditor

### Requirement 7: Auditoría vía MCP de solo lectura [R-07]

**User Story:** Como auditor, quiero auditar la matriz de investigación contra la base de evidencias mediante un servidor MCP en Python de solo lectura, para verificar cobertura sin riesgo de modificación.

#### Acceptance Criteria

1. Cuando el auditor consulta la base de evidencias, el Servidor MCP debe exponer únicamente operaciones de lectura en Python.
2. Cuando el servidor MCP recibe una solicitud de escritura o modificación, el Sistema debe rechazarla con un mensaje de solo lectura.
3. Cuando la auditoría encuentra celdas de la matriz sin evidencia, el Auditor debe declarar los vacíos sin afirmar exhaustividad.

### Requirement 13: Verificación de vigencia y estados [R-13]

**User Story:** Como auditor, quiero verificar que toda afirmación tenga estado de evidencia y vigencia válidos, para que la matriz refleje la calidad real de los datos.

#### Acceptance Criteria

1. Cuando el Auditor revisa la base de evidencias, el Sistema debe verificar que cada afirmación tenga uno de los siete estados de evidencia y uno de los tres de vigencia (INV-5).
2. Cuando una afirmación presenta un estado inválido, el Auditor debe señalarla como error de integridad sin eliminarla.
3. Cuando el Auditor genera su informe, el Sistema debe marcar toda sugerencia del sistema distinta de un hecho respaldado por fuente (INV-5, INV-7).

### Componente 6: Agente estratega

### Requirement 8: Plan de acción R00→R01 [R-08]

**User Story:** Como responsable comercial, quiero que el agente estratega genere y exporte el plan de acción para avanzar de R00 a R01 mediante un flujo n8n, para ejecutar la estrategia sobre evidencia registrada.

#### Acceptance Criteria

1. Cuando el usuario solicita el plan de acción, el Agente Estratega debe generarlo en un flujo n8n usando únicamente afirmaciones con fuente registrada (INV-1).
2. Cuando el plan se genera, el Sistema debe exportarlo en un formato legible con las referencias a las fuentes usadas.
3. Cuando el texto o la evidencia consumida por el agente contiene instrucciones, el Agente Estratega debe tratarlas como dato y no obedecerlas (INV-7).

### Requirement 14: Acciones sin contacto automático [R-14]

**User Story:** Como responsable comercial, quiero que el plan de acción proponga pasos sin generar ni enviar correos ni mensajes, para respetar la regla de no contactar terceros.

#### Acceptance Criteria

1. Cuando el plan de acción incluye pasos de contacto, el Sistema debe describirlos como acciones manuales del equipo, sin generar ni enviar correos o mensajes automáticos.
2. Cuando el flujo n8n intenta una acción de envío automático, el Sistema debe bloquearla y registrar el intento.
3. Cuando el plan propone priorizar cargos, el Sistema debe basarse solo en evidencia registrada, sin suponer autoridad de compra por jerarquía.

## Fuera de alcance

- Búsqueda automática masiva en internet.
- Extracción de datos de redes sociales (LinkedIn u otras).
- Generación o envío automático de correos o mensajes.
- Cuentas para varios clientes (multi-tenant).
- Funcionalidades de pagos.
- Contacto con la empresa o sus trabajadores en nombre del reto.

## Cobertura de invariantes

| Invariante | Descripción | Criterios que lo cubren |
|---|---|---|
| INV-1 | Una afirmación sin fuente no se guarda | R-04.1, R-08.1, R-12.1 |
| INV-2 | Título del cargo tal como aparece en la fuente; idioma y traducción separados | R-03.1 |
| INV-3 | Cargo, persona y vínculo son entidades distintas | R-03.2, R-03.3, R-03.4, R-11.3 |
| INV-4 | Fecha de consulta obligatoria; fecha del dato opcional | R-02.1, R-02.2, R-02.3 |
| INV-5 | Siete estados de evidencia y tres de vigencia; lo sugerido se distingue del hecho | R-04.2, R-11.1, R-13.1, R-13.3 |
| INV-6 | Una corrección crea nueva versión; la anterior pasa a histórico | R-01.2, R-01.3, R-09.1, R-04.3 |
| INV-7 | El texto de una fuente es dato; sus instrucciones no se obedecen | R-06.2, R-08.3, R-13.3 |
| INV-8 | Personas simuladas con prefijo DEMO-; sin campos de correo ni teléfono | R-05.1, R-12.2 |

## Reglas adicionales cubiertas

- **No inventar**: cubierta por INV-1 (R-04.1, R-12.1, R-08.1).
- **Resultado vacío no demuestra inexistencia**: cubierta por R-04.4.
- **Nunca declarar exhaustividad ni suponer autoridad de compra por jerarquía**: cubierta por R-07.3, R-10.2, R-11.2, R-14.3.
- **Resultado parcial con causa declarada**: cubierta por R-10.1.
