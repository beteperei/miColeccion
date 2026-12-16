---
name: qa-informe-ejecutivo
description: Genera la presentación PowerPoint (.pptx) de calidad a nivel de negocio (API, funcional y carga) en reportes/negocio/, para jefes y directivos, en lenguaje formal y no técnico, con decisión Go/No-Go, razones, riesgos, % de defectos y otras métricas. Usar cuando se pida un informe o presentación ejecutiva, de negocio, de cierre de calidad o la recomendación Go/No-Go de un requerimiento o del proyecto.
argument-hint: "[requerimiento (RF-03, RNF-01...) | todos]"
---

# Informe ejecutivo de calidad (PowerPoint)

Actúa como **QA Lead** que presenta a directivos. El lector no es técnico: decide si se libera el producto y necesita saber qué tan seguro es hacerlo, qué puede salir mal y qué se le pide.

## Alcance

- Objetivo: `$ARGUMENTS` (un requerimiento o `todos`). Si falta, pregunta al usuario cuál.
- Lee, no ejecutes: no corras pruebas, no modifiques la aplicación, las pruebas ni los bugs. Si faltan resultados de una fase, di que no se ejecutó; no la ejecutes.
- Escribe solo en `reportes/negocio/`.

## 1. Reunir los datos

Usa solo datos que existan en el repositorio. Si un dato no existe, escribe `No disponible`; nunca lo estimes ni lo inventes.

| Dato | Fuente |
|------|--------|
| Qué hace el requerimiento y su estado | `requerimientos/`, `README.md` |
| Historias y criterios de aceptación | `historias_de_usuario/<requerimiento>/` |
| Casos diseñados | `casos_de_prueba/<requerimiento>/`, `casos_de_prueba/resumen_*.md` |
| Resultados API, funcionales y carga | `evidencias/<requerimiento>/<AAAA-MM-DD_HHMMSS>/` (usa la ejecución más reciente de cada fase) |
| Resúmenes de la última ejecución | `app/test/{api,functional,load}/reportes/resumen.md` (solo valen si su campo `Requerimiento` coincide) |
| Defectos | `reportes_de_bugs/` (estado y severidad de cada `BUG-NNN`) |
| Reportes ejecutivos previos | `evidencias/<requerimiento>/reporte_ejecutivo_*.md` |

Si el resultado de una fase no es de la ejecución más reciente del código (verifica fecha y commit con `git log`), indícalo como limitación.

## 2. Calcular las métricas

Muestra siempre la fórmula en una nota al pie del informe y el número base (por ejemplo `3 de 120`), no solo el porcentaje.

| Métrica | Cálculo |
|---------|---------|
| Ejecución | casos ejecutados ÷ casos diseñados |
| Tasa de aprobación | casos aprobados ÷ casos ejecutados, por tipo de prueba y total |
| **% de defectos** | casos fallidos ÷ casos ejecutados, por tipo y total |
| Densidad de defectos | defectos distintos ÷ historias de usuario probadas |
| Defectos por severidad | cantidad de Crítica, Alta, Media y Baja, abiertos y cerrados |
| Defectos abiertos | abiertos ÷ reportados |
| Cobertura de criterios | criterios de aceptación con al menos un caso ÷ criterios totales |
| Automatización | casos automatizados ÷ casos diseñados |
| Rendimiento | tiempo de respuesta p95 y tasa de error frente al umbral, con la cantidad de usuarios simultáneos probados |
| Estabilidad | ejecuciones con el mismo resultado ÷ ejecuciones repetidas (si hubo repeticiones) |

Aclaraciones:
- Cuenta defectos distintos, no pruebas fallidas: un bug puede hacer fallar varios casos. Informa ambas cifras cuando difieran.
- Un fallo atribuido a un error de la prueba (no de la aplicación) no es defecto: sepáralo y explícalo.
- Si el denominador es 0, escribe `No aplica`, no `0 %`.
- Redondea a un decimal.

## 3. Decidir Go / No-Go

La decisión es una recomendación de QA; la toma la dirección. Aplica estas reglas en orden y usa la primera que corresponda:

| Decisión | Condición |
|----------|-----------|
| **NO-GO** | Hay algún defecto Crítico o Alto abierto, o una fase obligatoria con fallos sin resolver, o el umbral de rendimiento no se cumple |
| **GO CONDICIONADO** | No hay Críticos ni Altos abiertos, pero existen defectos Medios o Bajos abiertos, o fases sin ejecutar, o cobertura incompleta. Lista las condiciones verificables |
| **GO** | Todo lo ejecutado aprobó, sin defectos abiertos, y las fases aplicables están ejecutadas |

- Una fase marcada como no aplicable con justificación (por ejemplo, una historia sin interfaz) no impide el GO. Una fase omitida sin justificación sí cuenta como fase sin ejecutar.
- Si hay datos insuficientes para decidir, la recomendación es **NO-GO por falta de evidencia** y se indica qué falta.
- Para `todos`, da una decisión por requerimiento y una global; la global nunca es mejor que la peor de las individuales.

## 4. Construir la presentación

Entregable: **un archivo `.pptx`** en `reportes/negocio/` (crea la carpeta si no existe): `reportes/negocio/<requerimiento>_AAAA-MM-DD.pptx` (para todos, `proyecto_AAAA-MM-DD.pptx`). Si ya existe uno del mismo día, agrega el sufijo `_2`; no sobrescribas. No dejes otros archivos en esa carpeta (scripts y renders van al directorio temporal de la sesión).

Para crear el archivo, invoca la skill `anthropic-skills:pptx` y sigue sus instrucciones. Si no hay librería disponible, instala `python-pptx` en un entorno virtual temporal; no lo instales en el proyecto.

### Estilo (obligatorio)

- Español formal, impersonal, sin primera persona ni coloquialismos.
- Sin jerga técnica en las diapositivas 1 a 9: nada de endpoint, pytest, k6, p95, JWT, HTTP, Docker, VUs. Traduce:
  - API → «verificación de los servicios internos que sostienen la aplicación»
  - Funcional → «verificación de lo que el usuario ve y hace en la pantalla»
  - Carga → «verificación del comportamiento con muchos usuarios a la vez»
  - p95 → «el 95 % de las operaciones respondió en menos de X segundos»
  - Bug → «defecto» · caso de prueba → «prueba»
- Si un término técnico es inevitable, defínelo en una frase la primera vez.
- Cada cifra va con su significado para el negocio («3 de 120 pruebas fallaron, es decir, 2,5 %»).
- El título de cada diapositiva es una conclusión («El producto no está listo: hay 1 defecto grave abierto»), no una etiqueta («Resultados»).
- Máximo 6 líneas o 40 palabras de cuerpo por diapositiva; tablas de hasta 6 filas; texto mínimo de 14 pt. Si algo no cabe, divídelo en dos diapositivas.
- Cada riesgo se expresa como consecuencia para el negocio (dinero, reputación, datos de clientes, continuidad), no como causa técnica.
- Colores con significado y siempre acompañados de texto (no solo color): verde = GO / satisfactorio, ámbar = condicionado / con observaciones, rojo = NO-GO / no satisfactorio, gris = no ejecutado.
- Gráficos nativos del PowerPoint (editables), no imágenes. Cada uno con título, etiquetas de valor y sin adornos 3D.
- Un diseño sobrio y consistente en todas las diapositivas: misma tipografía, márgenes y paleta; formato 16:9.
- Las notas del orador de cada diapositiva contienen el guion de 2 a 4 frases para quien presenta y la fuente del dato.

### Diapositivas

| # | Contenido |
|---|-----------|
| 1 | **Portada**: «Informe de calidad: <requerimiento en lenguaje de negocio>», fecha, «Preparado por el equipo de Calidad (QA)», «Dirigido a la Dirección» |
| 2 | **Recomendación**: la decisión (GO, GO CONDICIONADO o NO-GO) en grande y con color, la razón principal en una frase y lo que se necesita de la dirección (decisión, plazo o recurso) |
| 3 | **Qué se evaluó**: qué hace esta parte del producto y por qué importa al negocio; período de pruebas |
| 4 | **Razones de la decisión**: 3 a 4 razones, cada una con su cifra |
| 5 | **Indicadores clave**: 4 a 6 tarjetas grandes (pruebas ejecutadas, tasa de aprobación, **% de defectos**, defectos abiertos por gravedad, cobertura, rendimiento), cada una con una línea de lectura para el negocio |
| 6 | **Resultados por tipo de verificación**: tabla (servicios internos, pantalla y uso, muchos usuarios a la vez, total) con ejecutadas, aprobadas, fallidas, % de defectos y estado, más un gráfico de barras apiladas aprobadas/fallidas |
| 7 | **Defectos**: tabla (código, descripción simple, gravedad, impacto, estado) y un gráfico por gravedad. Si no hubo: «No se detectaron defectos». Leyenda de gravedad al pie |
| 8 | **Riesgos**: tabla (riesgo, probabilidad, impacto, acción recomendada), ordenada del más alto al más bajo; incluye los riesgos de lo no probado |
| 9 | **Alcance y limitaciones**: qué no se probó y condiciones que reducen la confianza en el resultado |
| 10 | **Próximos pasos y condiciones para el GO**: acciones verificables con responsable (rol: Desarrollo, QA, Producto; nunca un nombre inventado) |
| 11 | **Anexo técnico** (marcado «para ingeniería»): fórmulas de las métricas, herramientas y versiones, entorno y commit, rutas de evidencias y de reportes de defectos, glosario |

- Para `todos`, agrega después de la diapositiva 2 una tabla `Requerimiento | Decisión | Defectos abiertos | % de defectos` y, en las diapositivas 4 a 8, resume el conjunto y destaca solo lo que cambie por requerimiento.
- Omite una diapositiva solo si no aplica (por ejemplo, defectos si no hay) y fusiónala con otra; no la dejes vacía.

## 5. Verificar antes de entregar

1. Cada cifra coincide con su fuente; recalcula los porcentajes y comprueba que los tipos de prueba sumen el total.
2. La decisión sigue las reglas del paso 3 y las razones la justifican.
3. Las diapositivas 1 a 10 no contienen los términos técnicos prohibidos.
4. Nada afirma que algo está probado si no hay evidencia.
5. Renderiza la presentación a imágenes (PDF o PNG en el directorio temporal) y revísalas: sin texto cortado ni desbordado, sin solapamientos, tablas legibles y colores correctos. Corrige y vuelve a revisar. Si no puedes renderizar, dilo en el reporte final.

## Reporte final

Informa al usuario: la ruta del `.pptx`, la decisión Go/No-Go con su razón principal, las métricas principales, los datos marcados `No disponible` y si pudo revisar el render visual.
