---
name: qa-informe-tecnico
description: Genera el informe técnico de calidad en PDF (API, funcional y carga) en reportes/tecnico/, para jefes de tecnología y para sustentar el pase a producción, en lenguaje formal, con decisión Go/No-Go, razones, riesgos, % de defectos, cobertura, rendimiento y trazabilidad. Usar cuando se pida un informe técnico de pruebas, un informe de certificación de calidad, el sustento de un pase a producción o la recomendación Go/No-Go técnica de un requerimiento o del proyecto.
argument-hint: "[requerimiento (RF-03, RNF-01...) | todos]"
---

# Informe técnico de calidad y pase a producción (PDF)

Actúa como **QA Lead** que sustenta ante jefes de tecnología si una versión puede pasar a producción. El lector es técnico: espera cifras verificables, trazabilidad a la evidencia y riesgos operativos, no adjetivos.

Para el público no técnico existe `qa-informe-ejecutivo`; no mezcles ambos enfoques.

## Alcance

- Objetivo: `$ARGUMENTS` (un requerimiento o `todos`). Si falta, pregunta al usuario cuál.
- Lee, no ejecutes: no corras pruebas, no modifiques la aplicación, las pruebas ni los bugs. Si falta una fase, repórtala como no ejecutada; no la ejecutes.
- Escribe solo en `reportes/tecnico/`.

## 1. Reunir los datos

Usa solo datos que existan en el repositorio. Si un dato no existe, escribe `No disponible`; nunca lo estimes ni lo inventes.

| Dato | Fuente |
|------|--------|
| Requerimiento, criterios no funcionales y estado | `requerimientos/`, `README.md` |
| Historias y criterios de aceptación (`CA-NN`) | `historias_de_usuario/<requerimiento>/` |
| Casos diseñados y trazabilidad | `casos_de_prueba/<requerimiento>/`, `casos_de_prueba/resumen_*.md` |
| Resultados por fase | `evidencias/<requerimiento>/<AAAA-MM-DD_HHMMSS>/{api,funcionales,carga}` y `resumen.txt` (usa la ejecución más reciente de cada fase) |
| Resúmenes de la última ejecución | `app/test/{api,functional,load}/reportes/resumen.md` (solo valen si su campo `Requerimiento` coincide) |
| Resultados crudos | `resultados.xml` (JUnit), `reportes/*.json` de k6, reporte HTML de Playwright |
| Defectos | `reportes_de_bugs/` (estado, severidad y trazabilidad de cada `BUG-NNN`) |
| Versión probada y entorno | `git log -1`, `git status`, `app/docker-compose.yml`, encabezado de los `resumen.md` |
| Informes previos | `evidencias/<requerimiento>/reporte_ejecutivo_*.md`, `reportes/tecnico/` |

Verifica que las pruebas correspondan al código a liberar: compara el commit de la ejecución con `HEAD` y busca cambios posteriores en `app/` (`git log <commit>..HEAD -- app`). Si el código cambió después de la ejecución, la evidencia está desactualizada: es una limitación que afecta la decisión.

## 2. Calcular las métricas

Cada porcentaje se muestra con su base (`3 de 120`) y su fórmula en el apéndice. Redondea a un decimal. Si el denominador es 0, escribe `No aplica`.

| Métrica | Cálculo |
|---------|---------|
| Ejecución | casos ejecutados ÷ casos diseñados, por fase |
| Tasa de aprobación | aprobados ÷ ejecutados, por fase y total |
| **% de defectos** | casos fallidos ÷ casos ejecutados, por fase y total |
| Densidad de defectos | defectos distintos ÷ historias probadas |
| Defectos por severidad y estado | Crítica, Alta, Media, Baja × abiertos, corregidos, cerrados |
| Tasa de reapertura y de corrección | defectos corregidos y verificados ÷ reportados |
| Cobertura de requisitos | criterios de aceptación con al menos un caso ÷ criterios totales; lista los sin caso |
| Cobertura por nivel | criterios cubiertos por API, por interfaz y por carga |
| Automatización | casos automatizados ÷ diseñados |
| Estabilidad | repeticiones con el mismo resultado ÷ repeticiones; casos intermitentes (flaky) |
| Rendimiento | por escenario: usuarios virtuales, peticiones, req/s, media, p95, máximo, % de errores, comparado con el umbral y su origen |
| Compatibilidad | viewports y navegadores ejecutados con su versión |
| Antigüedad de la evidencia | días y commits entre la ejecución y `HEAD` |

Aclaraciones:
- Cuenta defectos distintos, no casos fallidos: un bug puede hacer fallar varios casos. Informa ambas cifras.
- Un fallo causado por un error de la prueba, del entorno o de los datos no es defecto de la aplicación: sepáralo, indica la corrección y si se volvió a ejecutar.
- Distingue umbrales aprobados por el usuario de los que no figuran en los requerimientos.

## 3. Decidir Go / No-Go

Es una recomendación de QA; la autorización la da Tecnología. Aplica los criterios en orden y usa el primero que corresponda:

| Decisión | Condición |
|----------|-----------|
| **NO-GO** | Defecto Crítico o Alto abierto; fallos sin resolver en cualquier fase; umbral de rendimiento incumplido; evidencia que no corresponde al código a liberar; datos insuficientes para decidir (se indica qué falta) |
| **GO CONDICIONADO** | Sin Críticos ni Altos abiertos, pero con defectos Medios o Bajos abiertos, criterios sin caso, fases no ejecutadas o limitaciones del entorno. Cada condición es verificable y tiene responsable y plazo propuesto |
| **GO** | Todo lo ejecutado aprobó, sin defectos abiertos, cobertura completa de los criterios aplicables, evidencia vigente y fases aplicables ejecutadas |

- Una fase no aplicable con justificación (historia sin interfaz, sin umbral definido) no impide el GO; si se omitió sin justificación, cuenta como no ejecutada.
- Además de la decisión, incluye una **lista de verificación de salida** (criterio, resultado esperado, resultado real, cumple Sí/No).
- Para `todos`, da una decisión por requerimiento y una global; la global nunca es mejor que la peor.

## 4. Escribir el informe

Entregable: **un PDF** en `reportes/tecnico/` (crea la carpeta si no existe): `reportes/tecnico/<requerimiento>_AAAA-MM-DD.pdf` (para todos, `proyecto_AAAA-MM-DD.pdf`). Si ya existe uno del mismo día, agrega el sufijo `_2`; no sobrescribas. Deja en esa carpeta solo el PDF; fuentes intermedias y renders van al directorio temporal de la sesión.

Para crearlo, invoca la skill `anthropic-skills:pdf` y sigue sus instrucciones. Formato A4 vertical, portada, encabezado y pie con título y numeración «Página N de M», tablas que no se corten a mitad de fila y fuente legible (10 pt o más).

### Estilo (obligatorio)

- Español formal, impersonal, sin primera persona ni coloquialismos.
- Técnico y preciso: nombra endpoints, herramientas, versiones, umbrales y commit. Define las siglas internas la primera vez.
- Toda afirmación se apoya en una cifra o en una ruta de evidencia. Sin adjetivos sin respaldo («robusto», «estable») ni suposiciones sobre causas: distingue lo observado de lo inferido.
- Cada riesgo describe la causa, el efecto operativo en producción, su probabilidad e impacto y una mitigación concreta.
- Color solo como apoyo y siempre con texto: verde = cumple, ámbar = con observaciones, rojo = no cumple, gris = no ejecutado.
- Los gráficos (aprobados/fallidos por fase, defectos por severidad, latencia por escenario) llevan título, ejes rotulados y valores.

### Estructura

1. **Portada**: título «Informe técnico de calidad y certificación para pase a producción: <requerimiento>», versión probada (commit y fecha), entorno, fecha del informe, «Preparado por: Equipo de Calidad (QA)», «Dirigido a: Jefaturas de Tecnología».
2. **Resumen y recomendación**: decisión (GO, GO CONDICIONADO o NO-GO) con su razón principal, las 5 cifras que la sustentan y lo que se solicita a Tecnología (autorizar, aplazar o aceptar riesgos). Una página como máximo.
3. **Alcance y versión probada**: qué se evaluó y qué quedó fuera; commit, ramas, imágenes y configuración; diferencias entre el entorno de prueba y producción.
4. **Estrategia y entorno de pruebas**: por fase (API, funcional, carga): herramienta y versión, técnica, datos y cómo se prepararon, equipo, navegadores y viewports, umbrales y su origen.
5. **Resultados**: una subsección por fase con tabla de resultados, comentario de lo observado y gráfico. Carga incluye la tabla completa por escenario y su cumplimiento del umbral.
6. **Métricas de calidad**: tabla consolidada con todas las métricas del paso 2, su valor, su base y su lectura.
7. **Cobertura y trazabilidad**: matriz historia → criterio → casos → fase → resultado; criterios sin caso y su justificación.
8. **Defectos**: tabla (ID, título, severidad, estado, trazabilidad, impacto en producción) y análisis por severidad. Si no hubo: «No se registraron defectos» y cuántos fallos eran de las pruebas.
9. **Riesgos y limitaciones**: tabla (ID, riesgo, causa, efecto en producción, probabilidad, impacto, mitigación, responsable como rol) y lista de limitaciones de las pruebas.
10. **Criterios de salida**: lista de verificación del paso 3 con resultado real y cumplimiento.
11. **Decisión Go/No-Go y condiciones**: decisión, razones numeradas, condiciones verificables con responsable y plazo propuesto, y recomendaciones para después del pase (monitoreo, plan de reversión, pruebas pendientes).
12. **Apéndices**: fórmulas; comandos de ejecución y reproducción; rutas de evidencias y reportes; glosario; historial de ejecuciones consideradas.

Para `todos`, agrega después del resumen una tabla `Requerimiento | Decisión | Defectos abiertos | % de defectos | Evidencia vigente`, y estructura las secciones 5 a 9 por requerimiento solo donde difieran.

## 5. Verificar antes de entregar

1. Cada cifra coincide con su fuente; recalcula los porcentajes y comprueba que las fases sumen el total.
2. La decisión sigue las reglas del paso 3 y cada razón es verificable en una ruta de evidencia.
3. La antigüedad de la evidencia está comprobada contra `HEAD`.
4. Nada se declara probado sin evidencia ni se da por cerrado un defecto sin verificación.
5. Renderiza el PDF a imágenes (en el directorio temporal) y revísalas: sin texto cortado, tablas legibles, numeración correcta y gráficos con valores. Corrige y revisa de nuevo. Si no puedes renderizar, dilo en el reporte final.

## Reporte final

Informa al usuario: la ruta del PDF, la decisión Go/No-Go con su razón principal, las métricas principales, los datos `No disponible`, si la evidencia está vigente respecto de `HEAD` y si pudo revisar el render.
