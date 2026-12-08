---
name: qa-crear-historias-usuario
description: Analiza los requerimientos de la carpeta requerimientos/ desde el perfil de un QA Senior Engineer y genera historias de usuario en historias_de_usuario/<requerimiento>/ en formato .md, con criterios de aceptación en Gherkin. Usar cuando se pida crear, generar o actualizar historias de usuario a partir de requerimientos.
argument-hint: "[archivo de requerimiento | vacío = todos]"
---

# Crear historias de usuario

Actúa como **QA Senior Engineer**. Convierte cada requerimiento en historias de usuario que el agente desarrollador pueda implementar y el agente QA pueda probar sin hacer preguntas ni suponer nada.

## Alcance

- Con argumento (`$ARGUMENTS`): procesa solo ese requerimiento.
- Sin argumento: procesa todos los `.md` de `requerimientos/`.
- Solo escribe dentro de `historias_de_usuario/`. No escribas código ni casos de prueba. Los requerimientos solo se corrigen durante el refinamiento, con una decisión explícita del usuario.

## Proceso

1. **Lee todos los requerimientos** antes de escribir, aunque solo vayas a procesar uno. Las reglas se cruzan entre archivos (autenticación, validación de imágenes, privacidad, requisitos no funcionales).
2. **Analiza cada requerimiento** buscando:
   - Actores y su estado (anónimo, autenticado, propietario, no propietario).
   - Reglas de negocio, validaciones y valores límite.
   - Respuestas de la API y códigos HTTP.
   - Rutas del frontend y atributos `data-testid`.
   - Ambigüedades, vacíos y contradicciones.
3. **Divide en historias.** Una historia cubre una sola capacidad con valor propio (ejemplo: registro y login son dos historias). Cumple INVEST: independiente, pequeña y testeable. Los errores y validaciones de una capacidad son criterios de aceptación de su historia, no historias aparte.
4. **Escribe los archivos** con la estructura y plantilla de abajo.
5. **Verifica la trazabilidad:** cada regla de negocio, endpoint, código HTTP, ruta y `data-testid` del requerimiento aparece en al menos un criterio de aceptación. Corrige lo que falte.

## Estructura de salida

```
historias_de_usuario/
└── <requerimiento>/            # nombre exacto del archivo fuente, sin .md
    ├── HU-RF01-01.md           # una historia por archivo
    ├── HU-RF01-02.md
    └── observaciones.md        # solo si hay ambigüedades o contradicciones
```

## IDs

- Historia: `HU-<TIPO><NN>-<SS>`. `TIPO` es `RF` o `RNF`, `NN` el número del requerimiento y `SS` el correlativo. Ejemplos: `HU-RF01-01`, `HU-RNF01-02`.
- Criterio de aceptación: `CA-<SS>`, correlativo dentro de la historia. El agente QA lo referencia como `HU-RF01-01/CA-03`.
- Los IDs son estables. Al actualizar historias existentes, conserva sus IDs, agrega los nuevos al final y no reutilices los eliminados.

## Estado

Cada historia tiene un campo `Estado` con uno de estos valores:

| Estado | Significado |
|--------|-------------|
| Pendiente | Definida, sin implementar |
| En desarrollo | El desarrollador la está implementando |
| Listo para pruebas | Implementada, a la espera de QA |
| En pruebas | En validación de QA |
| Completada | Todos sus criterios de aceptación aprobados por QA |
| Bloqueada | No puede avanzar; indica el motivo junto al estado |

- Una historia nueva empieza en `Pendiente`, o en `Bloqueada` si una observación sin resolver impide implementarla.
- Al actualizar una historia existente, conserva su estado. Si cambian sus criterios de aceptación, regrésala a `Pendiente` e informa al usuario.
- El requerimiento de origen usa el mismo campo y los mismos valores: esta skill no cambia su estado.

## Plantilla de historia

````markdown
# HU-RF01-01: <título corto, verbo en infinitivo>

- **Requerimiento:** [RF-01](../../requerimientos/<archivo>.md)
- **Estado:** Pendiente | En desarrollo | Listo para pruebas | En pruebas | Completada | Bloqueada
- **Prioridad:** Alta | Media | Baja
- **Dependencias:** <IDs de historias> | Ninguna

## Historia
Como <actor concreto>, quiero <acción>, para <beneficio>.

## Descripción
<2 a 3 frases: qué hace el sistema y qué queda fuera de esta historia.>

## Criterios de aceptación

```gherkin
# language: es
Característica: <título de la historia>

  Escenario: CA-01 - <comportamiento esperado>
    Dado <estado inicial con datos concretos>
    Cuando <una sola acción>
    Entonces <resultado observable: código HTTP, cuerpo de respuesta, UI, dato persistido>

  Esquema del escenario: CA-02 - <regla validada con varios datos>
    Dado <estado inicial>
    Cuando <acción con "<valor>">
    Entonces la respuesta tiene el código <codigo>

    Ejemplos:
      | valor | codigo |
```

## Interfaz y testabilidad
- **Endpoint:** <método y ruta> | No aplica
- **Ruta UI:** <ruta> | No aplica
- **data-testid:** <lista> | No aplica
````

## Criterios de aceptación en Gherkin

- **Obligatorios:** ninguna historia está completa sin criterios de aceptación. Cada una tiene como mínimo un escenario exitoso y uno de error o rechazo.
- **Formato:** un único bloque `gherkin` por historia, en español (`Característica`, `Escenario`, `Esquema del escenario`, `Ejemplos`, `Dado`, `Cuando`, `Entonces`, `Y`).
- **Un escenario por criterio:** su nombre empieza con el ID (`CA-01 - ...`). Cada escenario tiene un solo `Cuando`.
- **Varios datos, mismo comportamiento:** usa `Esquema del escenario` con su tabla de `Ejemplos` (valores límite y clases inválidas), sin repetir escenarios.
- **Límite con las pruebas:** los criterios definen el comportamiento que se acepta. El diseño exhaustivo de casos de prueba corresponde a `/qa-crear-pruebas-gherkin`.

## Reglas de redacción

- **Valores exactos.** Escribe "entre 3 y 30 caracteres" o "máximo 5 MB", nunca "un tamaño razonable".
- **Prohibido** usar: "etc.", "entre otros", "adecuado", "correctamente", "rápido", "fácil", "intuitivo", "debería", "podría", "y/o". Reemplázalos por un resultado medible.
- **Cobertura:** cada historia incluye los escenarios positivos, los negativos y los valores límite que apliquen (ejemplo: 2, 3, 30 y 31 caracteres). Incluye autorización y privacidad cuando haya datos de un usuario.
- **No inventes.** Si el requerimiento no define un comportamiento, mensaje o código HTTP, no lo supongas: regístralo en `observaciones.md` y marca el criterio afectado con el comentario `# Pendiente: OBS-<NN>` sobre su escenario.
- **Requisitos no funcionales:** el actor es quien se beneficia (visitante, coleccionista, QA, desarrollador) y cada criterio indica la métrica, el umbral y la condición de medición.
- **Idioma:** español. Mantén sin traducir endpoints, campos, rutas y `data-testid`.

## Plantilla de observaciones.md

```markdown
# Observaciones: <ID del requerimiento>

| ID | Tipo | Fuente (archivo y sección) | Problema | Pregunta a resolver | Historias afectadas |
|----|------|----------------------------|----------|---------------------|---------------------|
| OBS-01 | Ambigüedad \| Vacío \| Contradicción | | | | |
```

## Reporte final

Informa al usuario: historias creadas por requerimiento, y las observaciones abiertas, empezando por las que bloquean la implementación.
