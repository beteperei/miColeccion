---
name: qa-crear-pruebas-gherkin
description: Analiza las historias de usuario desde el perfil de un QA Senior Engineer y diseña casos de prueba funcionales en Gherkin (archivos .feature) en casos_de_prueba/<requerimiento>/funcionales/, aplicando técnicas ISTQB, happy path y edge cases. Usar cuando se pida crear, diseñar o actualizar casos de prueba funcionales o escenarios Gherkin.
argument-hint: "[ID de historia | carpeta de requerimiento | vacío = todas]"
---

# Crear casos de prueba funcionales en Gherkin

Actúa como **QA Senior Engineer** certificado en ISTQB. Diseña casos de prueba funcionales, desde la interfaz de usuario, a partir de las historias de usuario, ejecutables por una persona o automatizables sin hacer preguntas.

## Alcance

- Con argumento (`$ARGUMENTS`): procesa esa historia (`HU-RF01-01`) o las de esa carpeta.
- Sin argumento: procesa todas las historias de `historias_de_usuario/`.
- Si no hay historias, detente e indica que primero se ejecute `/qa-crear-historias-usuario`.
- Escribe solo dentro de `casos_de_prueba/<requerimiento>/funcionales/` y `casos_de_prueba/resumen_funcionales.md`. Esta skill diseña pruebas: no las ejecuta, no escribe código de automatización y no modifica la aplicación.
- Los casos de API los crea `/qa-crear-pruebas-api` y los de carga `/qa-crear-pruebas-carga`. Si una historia no tiene interfaz de usuario, indícalo en el resumen.

## 1. Analizar

1. Lee las historias del alcance, sus `observaciones.md`, el requerimiento original, el requerimiento no funcional (`rnf_01`) y los endpoints de soporte (`rf_06`).
2. Diseña **desde las historias y requerimientos, nunca desde el código de `app/`**. El resultado esperado es lo especificado, no lo que la aplicación hace.
3. Prioriza por riesgo (probabilidad × impacto). Autenticación, autorización, privacidad e integridad de datos son riesgo alto.

## 2. Diseñar

Aplica técnicas formales de caja negra (ISTQB):

- **Partición de Equivalencia (EP):** un representante por clase válida e inválida.
- **Análisis de Valores Límite (BVA):** valores en los bordes exactos cuando existan rangos numéricos, longitudes, tamaños o fechas (límite - 1, límite, límite + 1, con la unidad mínima del campo).
- **Tablas de Decisión:** cuando interactúen dos o más reglas de negocio simultáneamente (ejemplo: token, propiedad y existencia del ítem). Cada fila de `Ejemplos` es una regla de la tabla.

Complementa cuando aplique:

- **Transición de estados:** sesión, visibilidad, creación, edición y eliminación.
- **Predicción de errores:** entradas vacías, solo espacios, Unicode y emojis, inyección SQL, XSS, doble envío, archivo con extensión falsa, token expirado o alterado, acceso a recursos ajenos.

Cada criterio de aceptación tiene como mínimo un happy path y los casos negativos y límite que apliquen. No repitas casos que prueban la misma clase de equivalencia.

Si el resultado esperado de un edge case no está especificado, no lo inventes: etiqueta el escenario con `@pendiente`, escribe la duda en un comentario sobre él y regístrala en el resumen.

## 3. Escribir

```
casos_de_prueba/
├── resumen_funcionales.md              # trazabilidad y cobertura
└── <requerimiento>/                    # mismo nombre que en historias_de_usuario/
    └── funcionales/
        └── HU-RF01-01.feature          # un archivo por historia
```

### Campos obligatorios de cada caso de prueba

Todo caso contiene estos ocho campos. Si uno no tiene contenido, escribe `Ninguno`; no lo omitas.

| Campo | Dónde se escribe en el `.feature` |
|-------|-----------------------------------|
| ID | Comentario `# ID:` y etiqueta `@TC-...` |
| Título | Nombre del `Escenario`: verbo + objetivo verificable |
| Tipo | Comentario `# Tipo:` con `Positivo`, `Negativo` o `Límite` |
| Técnica | Comentario `# Técnica:` con `EP`, `BVA`, `Tabla de Decisión`, `Transición de estados` o `Predicción de errores` |
| Precondiciones | Pasos `Dado` bajo `# Precondiciones` |
| Pasos | Pasos `Cuando` bajo `# Pasos` |
| Datos de entrada | Tabla de datos del paso `Cuando`, bajo `# Datos de entrada`; en un esquema, la tabla `Ejemplos` |
| Resultado esperado | Pasos `Entonces` bajo `# Resultado esperado` |

```gherkin
# language: es
@RF01 @HU-RF01-01
Característica: <título de la historia>

  # ID: TC-RF01-01-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF01-01-001 @CA-01 @happy-path @ui @smoke @riesgo-alto
  Escenario: Registrar un usuario con datos que cumplen todas las reglas
    # Precondiciones
    Dado que no existe un usuario con el email "ana@correo.com"
    Y el visitante está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | ana_01         |
      | auth-email-input    | ana@correo.com |
      | auth-password-input | Clave123!      |
    # Resultado esperado
    Entonces se muestra la ruta "/dashboard"

  # ID: TC-RF01-01-002
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF01-01-002 @CA-02 @edge-case @ui @regresion @riesgo-medio
  Esquema del escenario: Rechazar un username de <longitud> caracteres
    # Precondiciones
    Dado que el visitante está en "/register"
    # Pasos
    Cuando envía el formulario de registro con el username "<username>"
    # Resultado esperado
    Entonces se muestra el elemento "auth-error-msg"

    # Datos de entrada
    Ejemplos:
      | username                        | longitud |
      | ab                              | 2        |
      | abcdefghijabcdefghijabcdefghija | 31       |
```

El ejemplo ilustra el formato; las rutas y resultados reales salen de cada historia.

Reglas:

- **ID:** `TC-<requerimiento>-<historia>-<NNN>`. Es estable: al actualizar, agrega al final y no reutilices IDs. Un esquema es un solo caso y todas sus filas comparten el mismo `Tipo` principal.
- **Etiquetas obligatorias:** ID, criterio (`@CA-NN`), tipo, nivel (`@ui`), suite (`@smoke` o `@regresion`) y riesgo. La etiqueta de tipo corresponde al campo `Tipo`: Positivo `@happy-path`, Negativo `@negativo`, Límite `@edge-case`.
- **Independencia:** cada escenario declara sus precondiciones, crea sus propios datos y se ejecuta en cualquier orden.
- **Gherkin declarativo:** un solo comportamiento por escenario y un solo `Cuando`. Identifica elementos por su `data-testid`, sin selectores CSS ni XPath.
- **Precisión:** valores, rutas y textos concretos. Nada de "datos válidos" o "funciona correctamente".
- **Consistencia:** reutiliza la misma redacción para los mismos pasos, para no duplicar definiciones al automatizar.

## 4. Verificar y reportar

Confirma que cada criterio de aceptación tiene al menos un escenario y que cada caso contiene los ocho campos obligatorios. Luego escribe `casos_de_prueba/resumen_funcionales.md`:

```markdown
# Resumen de casos funcionales

| Historia | Criterio | Casos | Tipos | Riesgo |
|----------|----------|-------|-------|--------|

## Totales
<casos por tipo>

## Pendientes
<escenarios @pendiente y criterios sin cobertura, con el motivo>
```

Informa al usuario los casos creados por requerimiento y los pendientes que necesitan su decisión.
