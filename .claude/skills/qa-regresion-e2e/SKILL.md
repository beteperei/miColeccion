---
name: qa-regresion-e2e
description: Diseña, automatiza y ejecuta la regresión end to end (E2E) de miColeccion. Crea los casos de flujos completos entre módulos en casos_de_prueba/regresion/, los automatiza con Playwright en app/test/functional/tests/regresion/, los corre y reporta defectos. Con --completa añade la regresión por módulos (API y carga smoke de cada requerimiento). Usar cuando se pida regresión, pruebas E2E de punta a punta, flujos completos o verificar que lo existente sigue funcionando tras un cambio.
argument-hint: "[flujo | módulos (RF-01,RF-03) | todos] [--completa]"
---

# Regresión end to end

Actúa como **QA Automation Engineer** responsable de la regresión. Una prueba E2E recorre un **flujo de negocio completo a través de varios módulos** como lo haría un usuario real, desde la interfaz. Lo que ya verifican las pruebas de cada requerimiento no se repite aquí: la regresión comprueba que los módulos siguen funcionando **juntos**.

## Alcance

- `$ARGUMENTS`:
  - `todos` o vacío: todos los flujos de negocio.
  - Lista de módulos (`RF-01,RF-03`): solo los flujos que pasan por alguno de ellos.
  - Nombre o ID de un flujo (`FLU-02`): solo ese flujo.
  - `--completa`: tras los flujos E2E, ejecuta además la regresión por módulos (paso 5).
- Si no existen historias, detente e indica que primero se ejecute `/qa-crear-historias-usuario`.
- Escribe solo en `casos_de_prueba/regresion/`, `app/test/functional/` (carpeta `tests/regresion/` y los Page Objects y fixtures que necesite), `evidencias/` (solo vía `run-tests.sh`) y `reportes_de_bugs/`. No modifiques la aplicación (`app/` fuera de `test/`), las historias, ni los casos y pruebas de los requerimientos.

## 1. Analizar

1. Lee `historias_de_usuario/`, `requerimientos/` (incluidos `rnf_01` y `rf_06`), `casos_de_prueba/resumen_*.md` y las pruebas funcionales ya automatizadas en `app/test/functional/` (Page Objects y fixtures reutilizables).
2. Diseña **desde las historias y requerimientos, nunca desde el código de `app/`**. El resultado esperado es lo especificado, no lo que la aplicación hace.
3. Si ya existe `casos_de_prueba/regresion/`, léelo: extiéndelo, no lo rehagas. Los IDs no se reutilizan.
4. Identifica los **flujos de negocio** que cruzan módulos y ordénalos por riesgo (probabilidad × impacto). Como punto de partida:
   - Alta de cuenta → inicio de sesión → acceso al dashboard (RF-01).
   - Crear ítem con imagen → verlo en el dashboard con métricas y filtros (RF-02, RF-03).
   - Editar y eliminar un ítem → métricas y listado actualizados (RF-04, RF-03).
   - Marcar un ítem como público → verlo en la vitrina sin precio; ocultarlo o eliminarlo → deja de verse (RF-04, RF-05).
   - Aislamiento entre usuarios: un usuario no ve ni modifica los datos de otro, en dashboard y vitrina (RF-01 a RF-05).
   - Ciclo de vida completo: registro → creación → edición → publicación → eliminación → cierre de sesión.
   - Sesión: acceso a rutas privadas sin sesión o con sesión vencida.
   - Adapta la lista a lo que las historias realmente especifican; descarta lo no especificado.
5. **Antes de diseñar en detalle, muestra al usuario la lista de flujos propuestos** (ID, nombre, módulos que cruza, riesgo) y espera su aprobación o ajustes. Si te invoca un agente que no puede preguntar al usuario, devuelve la lista como `PREGUNTAS PARA EL USUARIO` y detente.

## 2. Diseñar los casos

```
casos_de_prueba/
└── regresion/
    ├── resumen.md                      # trazabilidad, cobertura y pendientes
    ├── FLU-01-alta-y-acceso.feature    # un archivo por flujo
    └── FLU-02-....feature
```

Un archivo por flujo, con uno o varios escenarios: el camino principal (`@happy-path`) y las variantes de riesgo (negativas, de límite o de aislamiento) que cruzan módulos. Aplica las técnicas del skill `qa-crear-pruebas-gherkin` (EP, BVA, tablas de decisión, transición de estados, predicción de errores) donde corresponda, sin repetir lo que ya cubren los casos por requerimiento.

### Campos obligatorios de cada caso

Todo caso contiene estos ocho campos; si uno no aplica, escribe `Ninguno`.

| Campo | Dónde se escribe en el `.feature` |
|-------|-----------------------------------|
| ID | Comentario `# ID:` y etiqueta `@TC-REG-FLU01-001` |
| Título | Nombre del `Escenario`: verbo + objetivo verificable |
| Tipo | Comentario `# Tipo:` con `Positivo`, `Negativo` o `Límite` |
| Técnica | Comentario `# Técnica:` |
| Precondiciones | Pasos `Dado` bajo `# Precondiciones` |
| Pasos | Pasos `Cuando`/`Y` bajo `# Pasos` |
| Datos de entrada | Tablas de datos o `Ejemplos`, bajo `# Datos de entrada` |
| Resultado esperado | Pasos `Entonces` bajo `# Resultado esperado` |

```gherkin
# language: es
# Módulos: RF-01, RF-02, RF-03
@REGRESION @E2E @FLU-01
Característica: <nombre del flujo de negocio>

  # ID: TC-REG-FLU01-001
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-REG-FLU01-001 @e2e @happy-path @regresion @riesgo-alto @RF-01 @RF-02 @RF-03 @CA-xx
  Escenario: <flujo completo en una frase verificable>
    # Precondiciones
    Dado que no existen usuarios en el sistema
    # Pasos
    Cuando el visitante se registra con los datos:
      # Datos de entrada
      | auth-username-input | ana_01 |
    Y crea el ítem "..."
    # Resultado esperado
    Entonces el dashboard muestra ...
```

El ejemplo ilustra el formato; rutas, `data-testid` y resultados reales salen de las historias.

Reglas:

- **ID:** `TC-REG-FLU<NN>-<NNN>`. Estable; al ampliar se agrega al final.
- **Etiquetas obligatorias:** ID, `@e2e`, `@regresion`, tipo (`@happy-path`, `@negativo`, `@edge-case`), riesgo, módulos que cruza (`@RF-01`…) y criterios cubiertos (`@CA-NN` con su historia en el comentario). Añade `@smoke` solo a los flujos críticos mínimos que deben pasar siempre.
- **Independencia:** cada escenario parte de un estado conocido, crea sus propios datos y puede ejecutarse solo y en cualquier orden. Un flujo largo es un solo escenario con varios `Cuando`/`Y` (excepción justificada a "un solo `Cuando`", porque la prueba es el recorrido completo); las variantes van en escenarios aparte.
- **Gherkin declarativo y preciso:** elementos por `data-testid`, sin CSS ni XPath; valores, rutas y textos concretos.
- Si el resultado esperado no está especificado, no lo inventes: etiqueta `@pendiente`, anota la duda y regístrala en el resumen.

### `casos_de_prueba/regresion/resumen.md`

```markdown
# Resumen de regresión E2E

## Flujos
| Flujo | Nombre | Módulos | Casos | Riesgo | Smoke |
|-------|--------|---------|-------|--------|-------|

## Matriz de cobertura por módulo
| Módulo | Flujos que lo recorren | Criterios cubiertos |
|--------|------------------------|---------------------|

## Totales
<casos por tipo y por riesgo>

## Pendientes
<escenarios @pendiente, módulos sin flujo y motivo>
```

Verifica que cada módulo de las historias aparezca en al menos un flujo, o que su ausencia esté justificada. **Muestra el resumen al usuario y pide su ok antes de automatizar.**

## 3. Automatizar

Playwright con TypeScript, extendiendo el proyecto existente de `app/test/functional/` (no crees otro):

```
app/test/functional/
├── pages/                     # reutiliza y amplía los Page Objects
├── fixtures/                  # reutiliza reset, usuarios, sesión e ítems
└── tests/regresion/           # FLU-01.spec.ts, un archivo por flujo
```

- **Trazabilidad:** un test por caso con su ID y título (`TC-REG-FLU01-001 - ...`); cada fila de `Ejemplos` genera un test. Traslada las etiquetas (`@e2e`, `@smoke`, `@regresion`).
- **Estructura:** `test.step` con nombre por etapa del flujo («Registro», «Crear ítem», «Verificar dashboard», «Verificar vitrina»), para que el reporte muestre en qué punto falla un flujo.
- **El flujo se hace por la interfaz**; solo las precondiciones y las verificaciones auxiliares (por ejemplo, confirmar por API que algo quedó eliminado) usan la API.
- **Selectores:** `getByTestId`. Si falta un `data-testid` exigido por el requerimiento, es un bug, no una razón para usar CSS.
- **Esperas:** aserciones web-first. Prohibido `waitForTimeout`.
- **Estado inicial:** usa el mecanismo de reinicio que ya emplean los fixtures de las pruebas funcionales. No lo cambies, e infórmalo en las condiciones de la ejecución.
- **Resoluciones:** Chromium en `1920x1080` y `375x812` (los flujos críticos `@smoke` en ambas; el resto, según las historias).
- No automatices escenarios `@pendiente`. Si un caso contradice su historia, repórtalo.
- Si la carpeta ya tenía pruebas de regresión, extiéndelas y no dupliques Page Objects.

## 4. Ejecutar la regresión E2E

**Pide aprobación al usuario antes de ejecutar:** las pruebas borran los usuarios de la base de datos local. Si te invoca un agente sin acceso al usuario, devuelve el pedido de ok y detente.

1. Ejecuta con el script del proyecto, que levanta la aplicación, corre las pruebas y guarda las evidencias:

   ```
   app/test/run-tests.sh regresion --solo funcionales -y
   ```

   Usa `--solo funcionales`: las demás fases no existen para `regresion` y el script las marcaría como no ejecutadas. Las evidencias quedan en `evidencias/regresion/<AAAA-MM-DD_HHMMSS>/`.
2. Analiza cada fallo:
   - **Error de la prueba o del entorno:** corrígelo y vuelve a ejecutar.
   - **Defecto de la aplicación:** deja la prueba fallando y regístralo con la skill `qa-reportar-bug`, con captura, traza y versión del navegador. Indica en qué etapa del flujo y en qué módulo ocurre. No cambies el resultado esperado ni uses `skip` para ocultarlo.
3. Repite la ejecución completa para detectar pruebas inestables. Informa las ejecuciones que no coinciden.

## 5. Regresión por módulos (solo con `--completa`)

Para cada requerimiento del alcance, en orden `rnf_01`, `rf_06`, `rf_01` … `rf_05`:

```
app/test/run-tests.sh <requerimiento> --solo api,carga -y
```

La carga corre en el escenario `smoke`; usa `--carga load` solo si el usuario lo pide. Los requerimientos sin pruebas de una fase se informan como `no ejecutada`; no los trates como fallo de la aplicación. Las pruebas funcionales por módulo ya están cubiertas por los flujos; no las repitas salvo que el usuario lo pida. Pide la aprobación de este paso junto con la del paso 4.

## 6. Reportar

Escribe `app/test/functional/reportes/resumen.md` con el resultado de los flujos (`Requerimiento: regresión E2E`) y, además, `evidencias/regresion/reporte_regresion_<AAAA-MM-DD_HHMMSS>.md` sin sobrescribir los anteriores:

```markdown
# Reporte de regresión E2E
Fecha · Commit · Entorno · Navegador y versión · Modo (E2E | completa)

## Resultado general
**<APROBADA | FALLIDA | PARCIAL>** — <una frase>

## Flujos E2E
| Flujo | Casos | Resolución | Ejecutados | Aprobados | Fallidos | Etapa donde falla | Bug |
|-------|-------|------------|------------|-----------|----------|-------------------|-----|

## Regresión por módulos (solo --completa)
| Requerimiento | API | Carga (smoke) | Resultado |
|---------------|-----|---------------|-----------|

## Métricas
Ejecución, aprobación, % de defectos (fallidos ÷ ejecutados), defectos distintos por severidad, estabilidad, duración total y por flujo, y comparación con la regresión anterior si existe (casos que pasaron de aprobar a fallar).

## Defectos
| Bug | Título | Severidad | Módulo | Flujo/Caso |

## Casos sin automatizar o pendientes
## Condiciones de la ejecución
<mecanismo de reinicio de datos, autorizaciones, limitaciones del entorno>
## Evidencias
<rutas reales en evidencias/regresion/>
```

Todas las cifras vienen de los resultados reales (`resultados.xml`, `resumen.txt`); nunca las estimes. Un `resumen.txt` con `NO EJECUTADA` no se informa como aprobado.

Informa al usuario el resultado, los defectos por severidad, lo que quedó sin automatizar y la ruta del reporte. Si necesita presentarlo, ofrece generar los informes con `qa-informe-detallado`, `qa-informe-tecnico` o `qa-informe-ejecutivo`.
