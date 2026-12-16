---
name: qa-informe-detallado
description: Genera el informe detallado de pruebas para el equipo de QA en Markdown (reportes/qa/), con resumen de métricas, resultados por fase (API, funcional y carga), detalle por caso, fallos analizados, defectos, cobertura, estabilidad y enlaces a las evidencias. Usar cuando se pida un informe, resumen o consolidado detallado de pruebas, un reporte de ejecución para QA o el estado de las pruebas de un requerimiento o del proyecto.
argument-hint: "[requerimiento (RF-03, RNF-01...) | todos]"
---

# Informe detallado de pruebas para QA

Actúa como **QA Engineer** que deja registro completo de lo ejecutado para que otro QA lo entienda, lo reproduzca y retome el trabajo sin preguntar. Es un documento de trabajo: preciso, completo y navegable, con enlaces a cada evidencia.

Para otros públicos existen `qa-informe-tecnico` (jefes de tecnología, PDF) y `qa-informe-ejecutivo` (directivos, PowerPoint); no los reemplaza.

## Alcance

- Objetivo: `$ARGUMENTS` (un requerimiento o `todos`). Si falta, pregunta al usuario cuál.
- Lee, no ejecutes: no corras pruebas ni modifiques la aplicación, las pruebas, las evidencias ni los bugs. Lo no ejecutado se reporta como tal.
- Escribe solo en `reportes/qa/`.

## 1. Reunir los datos

Usa solo datos que existan. Si falta uno, escribe `No disponible`; nunca lo estimes ni lo inventes. Las cifras vienen de los archivos de resultados, no de memoria ni de otros resúmenes.

| Dato | Fuente |
|------|--------|
| Requerimiento, historias y criterios (`CA-NN`) | `requerimientos/`, `historias_de_usuario/<requerimiento>/` |
| Casos diseñados | `casos_de_prueba/<requerimiento>/{api,funcionales,carga}`, `casos_de_prueba/resumen_*.md` |
| Ejecuciones | `evidencias/<requerimiento>/<AAAA-MM-DD_HHMMSS>/` con `resumen.txt` (fecha, commit y resultado por fase) |
| Resultados por caso | `resultados.xml` (JUnit) de cada fase, `reportes/*.json` de k6, reporte HTML y trazas de Playwright |
| Evidencias | capturas, videos, trazas, respuestas HTTP y logs dentro de cada carpeta de ejecución |
| Resúmenes de la última ejecución | `app/test/{api,functional,load}/reportes/resumen.md` (solo valen si su `Requerimiento` coincide) |
| Código de las pruebas | `app/test/{api,functional,load}/` |
| Defectos | `reportes_de_bugs/` |
| Versión y entorno | `git log -1`, encabezados de `resumen.md`, `app/docker-compose.yml` |

- Incluye **todas** las ejecuciones del requerimiento (no solo la última) en el historial, e identifica cuál es la ejecución de referencia de cada fase (la más reciente completa).
- Si una ejecución falló por un error de la prueba o del entorno y luego se corrigió, consérvala en el historial con su causa.
- Compara el commit de la ejecución de referencia con `HEAD` y revisa si `app/` cambió después (`git log <commit>..HEAD -- app`); si cambió, márcalo como evidencia desactualizada.

## 2. Calcular las métricas

Cada porcentaje lleva su base (`3 de 120`). Redondea a un decimal. Si el denominador es 0, escribe `No aplica`.

| Métrica | Cálculo |
|---------|---------|
| Ejecución | ejecutados ÷ diseñados, por fase |
| Aprobación | aprobados ÷ ejecutados, por fase y total |
| **% de defectos** | fallidos ÷ ejecutados, por fase y total |
| Omitidos | omitidos ÷ diseñados y su motivo |
| Defectos distintos | cantidad de `BUG-NNN`, por severidad y estado; casos fallidos por cada uno |
| Falsos fallos | fallos por error de la prueba, del entorno o de los datos ÷ fallos totales |
| Cobertura de criterios | criterios con al menos un caso ÷ totales; por nivel (API, interfaz, carga) |
| Automatización | automatizados ÷ diseñados |
| Estabilidad | repeticiones con el mismo resultado ÷ repeticiones; casos intermitentes |
| Duración | tiempo total y de los 5 casos más lentos por fase |
| Rendimiento | por escenario: VUs, peticiones, req/s, media, p95, máximo, % de errores, umbral y su origen |
| Compatibilidad | viewports y navegadores con su versión |
| Reproceso | ejecuciones necesarias hasta lograr una pasada completa |

Cuenta defectos distintos, no casos fallidos, e informa ambas cifras.

## 3. Escribir el informe

Un archivo Markdown: `reportes/qa/<requerimiento>_AAAA-MM-DD.md` (para todos, `proyecto_AAAA-MM-DD.md`). Crea la carpeta si no existe. Si ya existe uno del mismo día, agrega el sufijo `_2`; no sobrescribas.

### Reglas de redacción

- Español técnico, directo y en presente. Hechos observables; separa lo observado de lo inferido.
- Los IDs reales de los casos (`TC-API-RF03-03-006`), historias, criterios y bugs, siempre completos.
- **Toda evidencia es un enlace relativo** al archivo real, que debe existir (verifícalo con `ls`). Si falta, escribe `Pendiente` e indica qué captura se necesita; nunca inventes ni enlaces a archivos inexistentes. Enlaza las imágenes de fallos con `![descripción](ruta)` para que se vean en el informe.
- Redacta las rutas relativas desde `reportes/qa/` (por ejemplo `../../evidencias/...`).
- Oculta contraseñas, tokens y datos personales que aparezcan en logs o respuestas.
- Tablas para datos, prosa solo para análisis. Sin relleno: una sección sin contenido real se omite o se indica `No aplica` con el motivo.

### Estructura

```markdown
# Informe de pruebas: <requerimiento> — <nombre>

| Campo | Valor |
|-------|-------|
| Requerimiento | <ID y estado actual> |
| Fecha del informe | <AAAA-MM-DD> |
| Versión probada | <commit> · <vigente o desactualizada respecto de HEAD> |
| Entorno | <URLs, equipo, SO, Docker, ENV> |
| Herramientas | <pytest/httpx, Playwright, k6 con versiones> |
| Estado general | <Aprobada \| Con fallos \| Parcial \| No ejecutada> |

## 1. Resumen
<3 a 5 frases: qué se probó, resultado, defectos, qué falta.>

| Fase | Diseñados | Ejecutados | Aprobados | Fallidos | Omitidos | % de defectos | Estado |
|------|-----------|-----------|-----------|----------|----------|---------------|--------|
| API | | | | | | | |
| Funcional | | | | | | | |
| Carga | | | | | | | |
| **Total** | | | | | | | |

## 2. Métricas
<Tabla con todas las métricas del paso 2: métrica, valor, base y comentario.>

## 3. Historial de ejecuciones
| Ejecución | Fecha | Commit | Fases | Resultado | Motivo / observación | Evidencias |
|-----------|-------|--------|-------|-----------|----------------------|------------|
<Una fila por carpeta de `evidencias/`; marca la de referencia de cada fase.>

## 4. Pruebas de API
### Resultado
<Resumen y tabla por historia/criterio.>
### Detalle por caso
| ID del caso | Criterio | Descripción | Resultado | Variantes | Duración | Evidencia |
|-------------|----------|-------------|-----------|-----------|----------|-----------|
### Condiciones de la ejecución
<Datos, reinicios de base, autorizaciones, desviaciones.>

## 5. Pruebas funcionales
<Igual que API, con viewport y navegador por caso, y capturas, videos o trazas de cada fallo.>

## 6. Pruebas de carga
### Escenarios
| Endpoint | Escenario | VUs | Peticiones | Req/s | Media | p95 | Máx | Errores | Umbral | Resultado |
|----------|-----------|-----|-----------|-------|-------|-----|-----|---------|--------|-----------|
### Análisis
<Cumplimiento del umbral y su origen, comprobaciones, comportamiento en rampas, limitaciones del entorno.>
### Evidencias
<Enlaces a los JSON y reportes de k6.>

## 7. Fallos y defectos
### Defectos
| ID | Título | Severidad | Estado | Casos afectados | Reporte | Evidencia |
|----|--------|-----------|--------|-----------------|---------|-----------|
### Fallos que no son defectos
| Caso | Ejecución | Causa | Corrección | Repetición |
|------|-----------|-------|------------|------------|
<Si no hubo ninguno de los dos: «No se registraron defectos ni fallos».>
### Análisis de cada fallo
<Por fallo: caso, ejecución, esperado vs. obtenido, evidencia embebida y causa si se confirmó (distinguida de la sospecha).>

## 8. Cobertura y trazabilidad
| Historia | Criterio | API | Funcional | Carga | Resultado |
|----------|----------|-----|-----------|-------|-----------|
<Una fila por criterio; los sin caso se listan con su justificación.>

## 9. Pruebas no ejecutadas o no automatizadas
<Casos diseñados sin automatizar, omitidos o sin ejecutar, con motivo y quién debe resolverlo.>

## 10. Limitaciones y riesgos
<Lo que reduce la confianza: entorno local, umbrales no aprobados, datos, evidencia desactualizada, intermitencias.>

## 11. Pendientes y recomendaciones
<Acciones concretas y verificables para QA y desarrollo.>

## 12. Cómo reproducir
<Comandos exactos (por ejemplo `app/test/run-tests.sh <req> --solo api`), prerrequisitos y datos; tomados de los README, verificados.>

## 13. Fórmulas y fuentes
<Fórmulas de las métricas y lista de los archivos de los que salió cada cifra.>
```

Para `todos`, antepone a la sección 1 una tabla `Requerimiento | Estado | Ejecutados | Aprobados | Fallidos | % de defectos | Defectos abiertos` y genera las secciones 3 a 9 por requerimiento (o enlaza a informes por requerimiento ya existentes de la misma fecha).

## 4. Verificar antes de entregar

1. Cada cifra coincide con su fuente; recalcula porcentajes y comprueba que las fases sumen el total y que el detalle por caso sume lo ejecutado.
2. Todo enlace de evidencia resuelve a un archivo existente (compruébalos con un script o `ls`).
3. Todo fallo tiene su análisis, y cada defecto su reporte en `reportes_de_bugs/`.
4. No hay datos sensibles en las evidencias embebidas o citadas.
5. Nada afirma que algo está probado sin evidencia.

## Reporte final

Informa al usuario: la ruta del informe, el estado general, las métricas principales (ejecutados, aprobados, % de defectos), los defectos y fallos hallados, los enlaces a evidencias que quedaron `Pendiente` y los datos `No disponible`.
