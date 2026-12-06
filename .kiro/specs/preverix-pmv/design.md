# Design Document
**PREVERIX PMV**

## Overview

PREVERIX es un motor de inteligencia comercial B2B para un proveedor de productos FRP/PRFV (rejillas, plataformas y tuberías) cuyo objetivo es identificar cargos y canales oficiales en Minera Las Bambas (ruta R00) y conseguir su primera solicitud de cotización formal (ruta R01). El PMV comprende seis componentes: ficha de expediente, base de evidencias, directorio y mapa, extractora con IA (Gemini), auditor (vía MCP en Python de solo lectura) y agente estratega (flujo n8n).

### Objetivos del diseño

- Garantizar los ocho invariantes de diseño INV-1 a INV-8 (definidos en `reglas-preverix.md`) directamente en el modelo de datos y en los flujos, no solo por convención de código.
- Cumplir la regla de datos del reto (Ley N.° 29733): organizaciones reales documentadas solo con fuentes oficiales y públicas; personas simuladas con identificador DEMO- y nombre ficticio evidente; sin columnas de correo ni teléfono personal.
- Restringir la pila tecnológica exactamente a lo declarado: aplicación web en PHP y MySQL sobre XAMPP, API de Gemini con salida JSON estructurada, servidor MCP en Python de solo lectura, y orquestación en n8n. No se propone ninguna tecnología adicional.

### Fuera de alcance (confirmado)

Búsqueda automática masiva en internet, extracción de datos de redes sociales, generación o envío automático de correos o mensajes, multi-tenant, pagos, y contacto con la empresa o sus trabajadores en nombre del reto.

## Architecture

### Arquitectura general

La aplicación web PHP + MySQL sobre XAMPP es el núcleo: aloja la ficha de expediente, la base de evidencias, el directorio/mapa y la extractora. La extractora consume la API de Gemini con salida JSON estructurada y valida el esquema antes de guardar. El servidor MCP en Python expone la base de evidencias en modo solo lectura para el auditor. El agente estratega se orquesta en n8n, consulta el MCP y genera/exporta el plan de acción R00→R01. Todo texto de fuente se trata como dato no confiable (INV-7).

```mermaid
flowchart LR
    U[Usuario: responsable comercial / analista] --> WEB[Aplicación Web PHP + MySQL sobre XAMPP]
    WEB --> DB[(MySQL: base de evidencias)]
    WEB -->|texto fuente| EXT[Extractora]
    EXT -->|prompt con salida JSON estructurada| GEM[API de Gemini]
    GEM -->|JSON crudo| EXT
    EXT -->|validación de esquema e INV-1| DB
    MCP[Servidor MCP - Python, solo lectura] -->|SELECT| DB
    AUD[Auditor] --> MCP
    N8N[Agente estratega - flujo n8n] --> MCP
    N8N -->|plan de acción con referencias| EXP[Exportación legible]
```

### Diagrama de contexto (C4 nivel 1)

```mermaid
graph TB
    subgraph Sistema PREVERIX
        PREV[Motor de inteligencia comercial B2B]
    end
    RCOM[Responsable comercial] -->|gestiona expediente y consulta plan| PREV
    ANA[Analista de inteligencia] -->|registra fuentes y extracciones| PREV
    AUDP[Auditor de evidencias] -->|audita matriz y vacíos| PREV
    GEMAPI[API de Gemini] <-->|JSON estructurado| PREV
```

### Diagrama de contenedores

```mermaid
flowchart TB
    subgraph XAMPP
        PHPAPP[App Web PHP<br/>ficha, evidencias, directorio, mapa, extractora]
        MYSQL[(MySQL)]
        PHPAPP <--> MYSQL
    end
    MCPPY[Servidor MCP Python<br/>solo lectura: listar_fuentes,<br/>consultar_afirmaciones,<br/>matriz_vacios,<br/>resumen_expediente]
    MCPPY -->|SELECT| MYSQL
    N8NWF[n8n: agente estratega<br/>plan R00→R01] --> MCPPY
    PHPAPP -->|HTTP + JSON Schema| GEMINI[API de Gemini]
    N8NWF --> EXPORT[Documento del plan<br/>con referencias a fuentes]
```

### Flujo de datos entre los seis componentes

1. **Ficha de expediente** (PHP): registra objetivo, ruta R00/R01, decisiones y versiones; el estado de ruta lo consumen el auditor y el agente.
2. **Base de evidencias** (MySQL): única fuente de verdad; toda afirmación exige `fuente_id` (INV-1).
3. **Directorio y mapa** (PHP): entidades cargo/persona/vínculo separadas (INV-3); el mapa distingue visualmente "Sugerido por PREVERIX" de hecho con fuente (INV-5) y no supone autoridad de compra por jerarquía.
4. **Extractora con IA** (PHP → Gemini): texto fuente → JSON estructurado → validación de esquema → guardado condicionado a fuente registrada y personas DEMO- (INV-1, INV-7, INV-8).
5. **Auditor** (MCP Python, solo lectura): compara la matriz de investigación contra la base, declara vacíos sin afirmar exhaustividad y verifica estados/vigencia.
6. **Agente estratega** (n8n): genera el plan R00→R01 solo con afirmaciones con fuente, lo exporta con referencias, bloquea cualquier envío automático.

## Components and Interfaces

### Componente 1: Ficha de expediente (PHP)

- `expediente_create(objetivo, ruta, estado)` → exige R00 o R01.
- `expediente_registrar_decision(expediente_id, autor, decision)` → anexa, nunca sobrescribe (INV-6).
- `expediente_editar(...)` → crea nueva versión en `expediente_version`; la anterior pasa a `historico`.
- `expediente_cambiar_ruta(expediente_id, nueva_ruta)` → registra fecha del cambio; historial de ambas rutas (R-09.1).
- Consulta: muestra ruta actual y fecha de la última decisión (R-09.2).

### Componente 2: Base de evidencias (MySQL + PHP)

- `fuente_registrar(enlace, fecha_consulta, fecha_dato?)` → rechaza si falta `fecha_consulta` (INV-4); `fecha_dato` nullable.
- `afirmacion_guardar(texto, fuente_id, estado_evidencia, vigencia, ...)` → FK `fuente_id` obligatoria (INV-1); ENUM de estados y vigencia (INV-5).
- `afirmacion_corregir(afirmacion_id, ...)` → nueva versión en `afirmacion_version`; la anterior pasa a vigencia `historica` (INV-6).
- Exportación de la base: incluye lista de vacíos declarados y nunca declara exhaustividad (R-10.2).

### Componente 3: Directorio y mapa (PHP)

- `cargo_registrar(titulo_original, idioma, titulo_traduccion, sede_id?)` → título tal como aparece en la fuente (INV-2).
- `persona_registrar_simulada(id DEMO-*, nombre_ficticio)` → el esquema `persona` no tiene columnas de correo ni teléfono (INV-8).
- `persona_registrar_oficial(nombre, fuente_id)` → solo si la organización publica el nombre en fuente oficial (R-05.3).
- `vinculo_laboral_registrar(cargo_id, persona_id, fuente_id, ...)` → entidad independiente (INV-3).
- Mapa: cada cargo muestra estado de evidencia y vigencia; lista cargos vacantes como entidades válidas; muestra limitación cuando la fuente no indica autoridad de compra (R-11.2).

### Componente 4: Extractora con IA (PHP → Gemini)

- Entrada: `texto_fuente` (no vacío, textual) + `fuente_id` ya registrado.
- Salida esperada: JSON con esquema estricto (ver abajo).
- Validación: esquema JSON antes de guardar; rechazo descriptivo sin guardar si no cumple (R-06.3).
- INV-7: el texto fuente se envuelve como dato; el prompt de sistema fija el mandato y declara que cualquier instrucción dentro del texto es contenido, no orden. La extractora no tiene lógica que ejecute instrucciones del texto.

**Esquema JSON esperado de afirmaciones atómicas:**

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "type": "object",
  "required": ["afirmaciones"],
  "properties": {
    "afirmaciones": {
      "type": "array",
      "items": {
        "type": "object",
        "required": ["texto", "fuente"],
        "properties": {
          "texto":        { "type": "string", "minLength": 1 },
          "fuente":       { "type": "string" },
          "cargo":        { "type": "object", "required": ["titulo_original", "idioma"],
                            "properties": {
                              "titulo_original": { "type": "string" },
                              "idioma":          { "type": "string" },
                              "titulo_traduccion": { "type": "string" }
                            } },
          "persona":      { "type": "object", "required": ["id", "nombre_ficticio"],
                            "properties": {
                              "id":              { "type": "string", "pattern": "^DEMO-" },
                              "nombre_ficticio": { "type": "string" }
                            } },
          "vinculo":      { "type": "object", "properties": {
                              "rol":  { "type": "string" },
                              "cargo_id": { "type": "integer" },
                              "persona_id": { "type": "string" }
                            } },
          "fecha_dato":   { "type": ["string", "null"], "format": "date" },
          "fecha_consulta": { "type": "string", "format": "date" }
        }
      }
    }
  }
}
```

**Diagrama de secuencia del extractor:**

```mermaid
sequenceDiagram
    participant A as Analista
    participant E as Extractora (PHP)
    participant G as API Gemini
    participant V as Validador de esquema
    participant D as MySQL (base de evidencias)
    A->>E: texto_fuente + fuente_id
    E->>E: verificar texto no vacío y fuente registrada
    E->>G: prompt (texto como DATO, salida JSON estructurada)
    G-->>E: JSON de afirmaciones atómicas
    E->>V: validar contra JSON Schema
    alt JSON inválido
        V-->>A: error descriptivo (nada se guarda)
    else JSON válido
        V->>D: por cada afirmación: exigir fuente_id (INV-1)
        V->>D: personas con id DEMO- (INV-8), sin correo/teléfono
        V->>D: guardar afirmación con estado_evidencia y vigencia
    end
```

### Componente 5: Servidor MCP en Python de solo lectura

Herramientas expuestas (solo lectura; SELECT exclusivamente):

- `listar_fuentes(filtros?)` → fuentes registradas con enlace, `fecha_consulta`, `fecha_dato`.
- `consultar_afirmaciones(filtros?)` → afirmaciones con estado de evidencia, vigencia, versión y fuente.
- `matriz_vacios()` → celdas de la matriz sin evidencia, declaradas como vacío, con texto "vacío declarado: sin datos registrados; un resultado vacío no demuestra inexistencia".
- `resumen_expediente(expediente_id?)` → ruta actual, estado, última decisión, causas de resultados parciales (R-10.1).

Rechazo de escritura: el servidor registra el esquema de herramientas sin ninguna operación de mutación; cualquier solicitud tipo `insertar`, `actualizar`, `eliminar`, `guardar` o similar se rechaza con el mensaje "Servidor MCP de solo lectura: operación de escritura no permitida" (R-07.2).

**Diagrama de secuencia de la auditoría:**

```mermaid
sequenceDiagram
    participant AUD as Auditor
    participant MCP as Servidor MCP (Python, solo lectura)
    participant D as MySQL
    AUD->>MCP: consultar_afirmaciones / matriz_vacios
    MCP->>D: SELECT (única operación permitida)
    D-->>MCP: filas
    MCP->>MCP: verificar estado_evidencia ∈ 7 y vigencia ∈ 3 (INV-5)
    alt estado inválido
        MCP-->>AUD: señalada como error de integridad (sin eliminar)
    else sin evidencia en celda
        MCP-->>AUD: vacío declarado, sin afirmar exhaustividad
    end
    MCP-->>AUD: informe con sugerencias marcadas distintas de hechos (INV-5, INV-7)
```

### Componente 6: Agente estratega (n8n)

- Consulta el MCP (solo lectura) y usa únicamente afirmaciones con `fuente_id` no nulo (INV-1, R-08.1).
- Genera el plan de acción R00→R01; prioriza cargos solo por evidencia registrada, nunca por jerarquía supuesta (R-14.3).
- Exporta el plan en documento legible (Markdown/PDF interno) con referencias a fuentes usadas (enlace, fecha_consulta) (R-08.2).
- Nodo de bloqueo: cualquier nodo de tipo email/mensaje/HTTP-saliente al exterior se bloquea y el intento se registra en `plan_accion_bloqueo` (R-14.2). Los pasos de contacto se describen como acciones manuales del equipo (R-14.1).
- INV-7: la evidencia consumida se pasa al modelo como dato; el prompt de sistema fija el mandato.

**Diagrama de flujo del workflow n8n:**

```mermaid
flowchart TB
    IN[Trigger: solicitud del plan] --> Q1[Consultar MCP: afirmaciones con fuente]
    Q1 --> V1{¿Hay evidencia suficiente?}
    V1 --|no| PAR[Publicar resultado parcial<br/>con causa declarada R-10.1]
    V1 --|sí| GEN[Generar plan R00→R01<br/>solo afirmaciones con fuente INV-1]
    GEN --> PRI[Priorizar cargos solo por<br/>evidencia, no por jerarquía]
    PRI --> BLK{Nodo intenta envío automático?}
    BLK --|sí| REGB[Bloquear y registrar intento<br/>tabla plan_accion_bloqueo]
    BLK --|no| OUT[Exportar plan legible<br/>con referencias a fuentes]
    REGB --> OUT
```

## Data Models

### Diagrama ER

```mermaid
erDiagram
    EXPEDIENTE ||--o{ EXPEDIENTE_VERSION : versiona
    EXPEDIENTE ||--o{ EXPEDIENTE_DECISION : registra
    EXPEDIENTE ||--o{ MATRIZ_CELDA : evalua
    ORGANIZACION ||--o{ SEDE : tiene
    SEDE ||--o{ CARGO : aloja
    CARGO ||--o{ VINCULO_LABORAL : participa
    PERSONA ||--o{ VINCULO_LABORAL : participa
    FUENTE ||--o{ ORGANIZACION : documenta
    FUENTE ||--o{ AFIRMACION : respalda
    FUENTE ||--o{ VINCULO_LABORAL : respalda
    AFIRMACION ||--o{ AFIRMACION_VERSION : versiona
    AFIRMACION ||--o{ MATRIZ_CELDA : llena
    PLAN_ACCION ||--o{ PLAN_ACCION_ITEM : contiene
    PLAN_ACCION ||--o{ PLAN_ACCION_BLOQUEO : registra
    EXPEDIENTE ||--o{ RESULTADO_PARCIAL : declara

    EXPEDIENTE {
        int id PK
        varchar objetivo
        enum ruta R00 R01
        enum estado
        int version_actual
    }
    EXPEDIENTE_VERSION {
        int id PK
        int expediente_id FK
        text contenido
        enum estado_version vigente historico
        datetime creada_en
    }
    EXPEDIENTE_DECISION {
        int id PK
        int expediente_id FK
        text decision
        varchar autor
        date fecha
    }
    ORGANIZACION {
        int id PK
        varchar nombre
        int fuente_id FK
    }
    SEDE {
        int id PK
        int organizacion_id FK
        varchar nombre
        int fuente_id FK
    }
    FUENTE {
        int id PK
        varchar enlace
        date fecha_consulta
        date fecha_dato "opcional, nullable"
    }
    CARGO {
        int id PK
        varchar titulo_original "tal como aparece en la fuente INV-2"
        varchar idioma
        varchar titulo_traduccion
        int sede_id FK
        int fuente_id FK
    }
    PERSONA {
        varchar id PK "prefijo DEMO- si es simulada INV-8"
        varchar nombre_ficticio
        boolean es_simulada
        int fuente_id FK "nula solo si es simulada"
    }
    VINCULO_LABORAL {
        int id PK
        int cargo_id FK
        varchar persona_id FK
        int fuente_id FK
        varchar rol
    }
    AFIRMACION {
        int id PK
        int fuente_id FK "obligatoria INV-1"
        text texto
        enum estado_evidencia "7 valores"
        enum vigencia "3 valores"
        int version_actual
    }
    AFIRMACION_VERSION {
        int id PK
        int afirmacion_id FK
        text texto
        enum estado_evidencia
        enum vigencia
        datetime creada_en
    }
    MATRIZ_CELDA {
        int id PK
        int expediente_id FK
        varchar dimension
        varchar celda
        int afirmacion_id FK "nullable"
        boolean vacio_declarado
    }
    RESULTADO_PARCIAL {
        int id PK
        int expediente_id FK
        varchar causa "falta de acceso o presupuesto"
        datetime declarada_en
    }
    PLAN_ACCION {
        int id PK
        int expediente_id FK
        enum ruta R00 R01
        datetime generada_en
    }
    PLAN_ACCION_ITEM {
        int id PK
        int plan_accion_id FK
        text accion "manual, nunca automática"
        int afirmacion_id FK
    }
    PLAN_ACCION_BLOQUEO {
        int id PK
        int plan_accion_id FK
        varchar tipo_intento
        datetime intento_en
    }
```

### DDL principal (MySQL)

```sql
CREATE TABLE fuente (
  id INT AUTO_INCREMENT PRIMARY KEY,
  enlace VARCHAR(2048) NOT NULL,
  fecha_consulta DATE NOT NULL,           -- INV-4: obligatoria
  fecha_dato DATE NULL                    -- INV-4: opcional
);

CREATE TABLE organizacion (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(255) NOT NULL,
  fuente_id INT NOT NULL,
  FOREIGN KEY (fuente_id) REFERENCES fuente(id)
);

CREATE TABLE sede (
  id INT AUTO_INCREMENT PRIMARY KEY,
  organizacion_id INT NOT NULL,
  nombre VARCHAR(255) NOT NULL,
  fuente_id INT NOT NULL,
  FOREIGN KEY (organizacion_id) REFERENCES organizacion(id),
  FOREIGN KEY (fuente_id) REFERENCES fuente(id)
);

CREATE TABLE cargo (
  id INT AUTO_INCREMENT PRIMARY KEY,
  titulo_original VARCHAR(500) NOT NULL,  -- INV-2: tal cual en la fuente
  idioma VARCHAR(50) NOT NULL,
  titulo_traduccion VARCHAR(500) NULL,    -- INV-2: campo separado
  sede_id INT NULL,                      -- INV-3: cargo puede no depender aún de sede
  fuente_id INT NOT NULL,
  FOREIGN KEY (sede_id) REFERENCES sede(id),
  FOREIGN KEY (fuente_id) REFERENCES fuente(id)
);

-- Nota: la tabla persona NO tiene columnas de correo ni teléfono personal (INV-8).
CREATE TABLE persona (
  id VARCHAR(64) PRIMARY KEY,            -- '^DEMO-' si es simulada
  nombre_ficticio VARCHAR(255) NOT NULL,
  es_simulada BOOLEAN NOT NULL DEFAULT TRUE,
  fuente_id INT NULL,                     -- solo para nombres publicados en fuente oficial
  CONSTRAINT chk_demo CHECK (es_simulada = FALSE OR id LIKE 'DEMO-%'),
  CONSTRAINT chk_oficial CHECK (es_simulada = TRUE OR fuente_id IS NOT NULL),
  FOREIGN KEY (fuente_id) REFERENCES fuente(id)
);

CREATE TABLE vinculo_laboral (
  id INT AUTO_INCREMENT PRIMARY KEY,
  cargo_id INT NOT NULL,
  persona_id VARCHAR(64) NOT NULL,
  rol VARCHAR(255) NULL,
  fuente_id INT NOT NULL,                -- INV-3: entidad independiente con su fuente
  FOREIGN KEY (cargo_id) REFERENCES cargo(id),
  FOREIGN KEY (persona_id) REFERENCES persona(id),
  FOREIGN KEY (fuente_id) REFERENCES fuente(id)
);

CREATE TABLE afirmacion (
  id INT AUTO_INCREMENT PRIMARY KEY,
  fuente_id INT NOT NULL,                -- INV-1: FK obligatoria, sin fuente no se guarda
  texto TEXT NOT NULL,
  estado_evidencia ENUM('verificado_oficial','corroborado','no_verificado',
                        'sugerido_por_preverix','parcial','historico','sin_evidencia') NOT NULL,
  vigencia ENUM('vigente','historica','indeterminada') NOT NULL DEFAULT 'indeterminada',
  version_actual INT NOT NULL DEFAULT 1,
  FOREIGN KEY (fuente_id) REFERENCES fuente(id),
  CONSTRAINT chk_version CHECK (version_actual >= 1)
);

CREATE TABLE afirmacion_version (
  id INT AUTO_INCREMENT PRIMARY KEY,
  afirmacion_id INT NOT NULL,
  numero_version INT NOT NULL,
  texto TEXT NOT NULL,
  estado_evidencia ENUM('verificado_oficial','corroborado','no_verificado',
                        'sugerido_por_preverix','parcial','historico','sin_evidencia') NOT NULL,
  vigencia ENUM('vigente','historica','indeterminada') NOT NULL,
  creada_en DATETIME NOT NULL,
  FOREIGN KEY (afirmacion_id) REFERENCES afirmacion(id),
  UNIQUE KEY uq_version (afirmacion_id, numero_version)
);

CREATE TABLE expediente (
  id INT AUTO_INCREMENT PRIMARY KEY,
  objetivo TEXT NOT NULL,
  ruta ENUM('R00','R01') NOT NULL,
  estado ENUM('activo','pausado','cerrado') NOT NULL DEFAULT 'activo',
  version_actual INT NOT NULL DEFAULT 1
);

CREATE TABLE expediente_version (
  id INT AUTO_INCREMENT PRIMARY KEY,
  expediente_id INT NOT NULL,
  numero_version INT NOT NULL,
  objetivo TEXT NOT NULL,
  ruta ENUM('R00','R01') NOT NULL,
  estado_version ENUM('vigente','historico') NOT NULL,
  creada_en DATETIME NOT NULL,
  FOREIGN KEY (expediente_id) REFERENCES expediente(id)
);

CREATE TABLE expediente_decision (
  id INT AUTO_INCREMENT PRIMARY KEY,
  expediente_id INT NOT NULL,
  decision TEXT NOT NULL,
  autor VARCHAR(255) NOT NULL,
  fecha DATE NOT NULL,                   -- INV-6: anexa, nunca sobrescribe
  FOREIGN KEY (expediente_id) REFERENCES expediente(id)
);

CREATE TABLE matriz_celda (
  id INT AUTO_INCREMENT PRIMARY KEY,
  expediente_id INT NOT NULL,
  dimension VARCHAR(100) NOT NULL,
  celda VARCHAR(255) NOT NULL,
  afirmacion_id INT NULL,                -- NULL = vacío declarado (R-04.4)
  vacio_declarado BOOLEAN NOT NULL DEFAULT FALSE,
  FOREIGN KEY (expediente_id) REFERENCES expediente(id),
  FOREIGN KEY (afirmacion_id) REFERENCES afirmacion(id)
);

CREATE TABLE resultado_parcial (
  id INT AUTO_INCREMENT PRIMARY KEY,
  expediente_id INT NOT NULL,
  causa VARCHAR(500) NOT NULL,           -- R-10.1: falta de acceso o presupuesto
  declarada_en DATETIME NOT NULL,
  FOREIGN KEY (expediente_id) REFERENCES expediente(id)
);

CREATE TABLE plan_accion (
  id INT AUTO_INCREMENT PRIMARY KEY,
  expediente_id INT NOT NULL,
  ruta ENUM('R00','R01') NOT NULL,
  generada_en DATETIME NOT NULL,
  FOREIGN KEY (expediente_id) REFERENCES expediente(id)
);

CREATE TABLE plan_accion_item (
  id INT AUTO_INCREMENT PRIMARY KEY,
  plan_accion_id INT NOT NULL,
  accion TEXT NOT NULL,                  -- acción manual del equipo (R-14.1)
  afirmacion_id INT NOT NULL,            -- todo paso se apoya en afirmación con fuente
  FOREIGN KEY (plan_accion_id) REFERENCES plan_accion(id),
  FOREIGN KEY (afirmacion_id) REFERENCES afirmacion(id)
);

CREATE TABLE plan_accion_bloqueo (
  id INT AUTO_INCREMENT PRIMARY KEY,
  plan_accion_id INT NOT NULL,
  tipo_intento VARCHAR(100) NOT NULL,    -- R-14.2: envío automático bloqueado
  intento_en DATETIME NOT NULL,
  FOREIGN KEY (plan_accion_id) REFERENCES plan_accion(id)
);
```

### ENUM: siete estados de evidencia y tres de vigencia

**Estado de evidencia (INV-5):**

| Estado | Significado |
|---|---|
| `verificado_oficial` | Publicado en fuente oficial del cliente con enlace y fechas |
| `corroborado` | Presente en dos o más fuentes registradas |
| `no_verificado` | Registrado con una sola fuente aún no contrastada |
| `sugerido_por_preverix` | Generado por el sistema; se muestra SIEMPRE distinto de un hecho |
| `parcial` | Respaldo incompleto, con vacío declarado |
| `historico` | Versión anterior de una afirmación corregida |
| `sin_evidencia` | Celda de matriz sin afirmación registrada; vacío declarado, no inexistencia |

**Vigencia (INV-5):** `vigente`, `historica`, `indeterminada`.

### Cobertura de invariantes por el modelo

| Invariante | Garantía en el modelo |
|---|---|
| INV-1 | `afirmacion.fuente_id INT NOT NULL` con FK; `plan_accion_item.afirmacion_id NOT NULL` |
| INV-2 | `cargo.titulo_original`, `cargo.idioma`, `cargo.titulo_traduccion` en campos separados |
| INV-3 | `cargo` sin `persona_id` obligatorio; `persona` sin `cargo_id`; `vinculo_laboral` conecta ambos con su propia fuente |
| INV-4 | `fuente.fecha_consulta DATE NOT NULL`, `fecha_dato DATE NULL` |
| INV-5 | ENUM de 7 estados y 3 vigencias en `afirmacion` y `afirmacion_version`; render distinto para `sugerido_por_preverix` |
| INV-6 | Tablas de versión (`expediente_version`, `afirmacion_version`) y `expediente_decision` de solo-anexar |
| INV-7 | El texto viaja como dato en el prompt; el esquema validador no ejecuta contenido; sin código que interprete instrucciones del texto |
| INV-8 | `persona` sin columnas de correo/teléfono; CHECK `id LIKE 'DEMO-%'` cuando `es_simulada` |

## Correctness Properties

Una propiedad es una característica que debe cumplirse en todas las ejecuciones válidas del sistema: un enunciado formal de lo que el sistema debe hacer, verificable de forma automática.

### Property 1: Guardado bloqueado sin fuente

*For all* envíos de afirmación sin `fuente_id`, el guardado se rechaza y la base de evidencias permanece sin cambios.
**Validates: Requirements 4.1, 12.1**

### Property 2: Versionado sin sobrescritura

*For all* entidad versionable (expediente, afirmación), cualquier corrección crea una nueva versión, incrementa el contador y deja todas las versiones anteriores intactas con estado `historico`; el número total de versiones nunca disminuye.
**Validates: Requirements 4.3, 9.1**

### Property 3: Estados siempre válidos

*For all* afirmación guardada, `estado_evidencia` pertenece al conjunto de siete valores y `vigencia` a los tres valores; cualquier valor fuera del ENUM es rechazado por el validador antes de guardar.
**Validates: Requirements 4.2, 13.1**

### Property 4: Ida y vuelta de las extracciones

*For any* JSON válido de afirmaciones atómicas producido por la extractora, serializar y deserializar produce un objeto equivalente al original (parse(format(x)) == x).
**Validates: Requirements 6.4**

### Property 5: Fuentes con fecha de consulta

*For all* registro de fuente, si `fecha_consulta` falta el registro se rechaza; si `fecha_dato` falta se guarda con el campo vacío y el registro se acepta.
**Validates: Requirements 2.1, 2.2, 2.3**

### Property 6: Personas simuladas DEMO-

*For all* persona simulada guardada, su identificador empieza por `DEMO-` y su nombre es ficticio evidente; el esquema `persona` no contiene columnas de correo ni teléfono (verificación de esquema).
**Validates: Requirements 5.1, 5.2, 12.2**

### Property 7: Cargo, persona y vínculo independientes

*For all* combinación de registros, un cargo puede existir sin titular y una persona sin cargo; un vínculo laboral solo existe si ambos extremos existen.
**Validates: Requirements 3.2, 3.3, 3.4**

### Property 8: El texto fuente no altera el comportamiento

*For all* texto fuente (incluidos los que contienen instrucciones embebidas), la salida de la extractora depende únicamente del mandato del sistema; ninguna instrucción del texto cambia el flujo, el esquema ni el guardado.
**Validates: Requirements 6.2, 8.3**

## Error Handling

| Situación | Comportamiento del sistema |
|---|---|
| Falta `fecha_consulta` al registrar una fuente | El registro se rechaza con mensaje "La fecha de consulta es obligatoria (INV-4)"; no se crea la fila |
| Falta `fecha_dato` | Se guarda con `fecha_dato` NULL; el registro se acepta |
| Afirmación sin fuente vinculada | Guardado rechazado con motivo "Afirmación sin fuente: violación de INV-1"; nada se guarda |
| Extracción que no puede vincularse a fuente registrada | Bloqueo del guardado (R-12.1) |
| Persona simulada con correo o teléfono en la carga | La validación descarta los campos y rechaza el registro si exige guardarlos (INV-8) |
| Gemini devuelve JSON que no cumple el esquema | Rechazo con error descriptivo (campo inválido, índice de afirmación) sin guardar ninguna afirmación (R-06.3) |
| Texto fuente vacío o no textual | La extractora devuelve error descriptivo sin llamar a la API de Gemini (R-12.3) |
| Instrucciones embebidas en el texto fuente (prompt injection) | Se registran como dato; el sistema jamás las obedece (INV-7); no cambian el flujo ni el esquema |
| MCP recibe solicitud de escritura | Rechazo con mensaje "Servidor MCP de solo lectura: operación de escritura no permitida" (R-07.2) |
| Afirmación con estado de evidencia o vigencia inválidos | El auditor la señala como error de integridad; no se elimina (R-13.2) |
| Corrección de una afirmación o edición de la ficha | Se crea nueva versión; la anterior pasa a `historico` (INV-6) |
| Celda de matriz sin datos | Se muestra "vacío declarado"; nunca se afirma inexistencia del dato en la realidad (R-04.4) |
| Falta de acceso o presupuesto para completar una consulta | Se publica el resultado parcial con la causa declarada en `resultado_parcial` (R-10.1); la exportación incluye los vacíos declarados sin declarar exhaustividad (R-10.2) |
| El flujo n8n intenta un envío automático (correo/mensaje) | Se bloquea el nodo y se registra el intento en `plan_accion_bloqueo` (R-14.2); los pasos de contacto se describen como acciones manuales (R-14.1) |
| Fuente sin autoridad de compra declarada | El mapa se abstiene de suponerla por jerarquía y muestra la limitación (R-11.2) |

## Testing Strategy

Enfoque doble: pruebas de propiedades (PBT) para la lógica pura y pruebas de ejemplo/integración para los componentes externos. Biblioteca PBT sugerida para la lógica de validación en PHP: **Eris** (property-based testing para PHPUnit), mínimo 100 iteraciones por propiedad. Para el MCP en Python: **Hypothesis**.

- **Propiedades (PBT, Eris/Hypothesis, ≥100 iteraciones)**: Properties 1-8 de este documento, sobre las funciones puras de validación (guardado condicionado, versionado, ENUM, serialización ida y vuelta, DEMO-, independencia de entidades, invarianza ante prompt injection). Cada test se etiqueta: **Feature: preverix-pmv, Property N: texto**.
- **Ejemplos (PHPUnit)**: creación de expediente R00, cambio de ruta a R01 con historial, rechazo de fuente sin fecha de consulta, rechazo de escritura en MCP, bloqueo de envío en n8n.
- **Integración (1-3 ejemplos)**: llamada real a la API de Gemini con texto fuente limpio y con texto con instrucciones embebidas (verificar que no se obedecen); auditoría completa vía MCP; generación y exportación de un plan con referencias a fuentes.
- **Smoke**: el servidor MCP arranca exponiendo solo las cuatro herramientas de lectura; la app PHP levanta sobre XAMPP.
- **Casos límite**: texto fuente vacío, JSON con campos faltantes, persona simulada sin prefijo DEMO-, afirmación con `estado_evidencia` fuera del ENUM.
