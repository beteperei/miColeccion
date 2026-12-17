# Resumen de regresión E2E

Diseñado desde las historias y requerimientos (HU-RF01-01 a HU-RF05-03). Resoluciones: Chromium 1920x1080 en todos los casos y 375x812 además en los `@smoke` (FLU-01-001, FLU-02-001, FLU-04-001 y FLU-06-001).

## Flujos
| Flujo | Nombre | Módulos | Casos | Riesgo | Smoke |
|-------|--------|---------|-------|--------|-------|
| FLU-01 | Alta de cuenta, inicio de sesión y acceso al dashboard | RF-01, RF-03 | 4 | Alto | TC-REG-FLU01-001 |
| FLU-02 | Crear un ítem con imagen y verlo en el dashboard con métricas y filtros | RF-01, RF-02, RF-03 | 5 | Alto | TC-REG-FLU02-001 |
| FLU-03 | Editar y eliminar un ítem con métricas y listado actualizados | RF-03, RF-04 | 5 | Alto | No |
| FLU-04 | Publicar un ítem y verlo en la vitrina sin precio; ocultarlo o eliminarlo lo retira | RF-02, RF-03, RF-04, RF-05 | 5 | Alto | TC-REG-FLU04-001 |
| FLU-05 | Aislamiento entre usuarios | RF-01 a RF-05 | 5 | Alto | No |
| FLU-06 | Ciclo de vida completo | RF-01 a RF-05 | 1 | Medio | TC-REG-FLU06-001 |
| FLU-07 | Sesión y acceso a rutas privadas | RF-01, RF-03, RF-05 | 5 | Alto | No |

## Casos
| ID | Tipo | Riesgo | Técnica | Criterios (historia CA) |
|----|------|--------|---------|--------------------------|
| TC-REG-FLU01-001 | Positivo | Alto | Transición de estados | RF01-01 CA-10; RF01-03 CA-01; RF01-02 CA-05; RF03-04 CA-08 |
| TC-REG-FLU01-002 | Negativo | Alto | Partición de equivalencia | RF01-01 CA-11; RF01-02 CA-05 |
| TC-REG-FLU01-003 | Negativo | Alto | Tabla de decisión (3 ejemplos) | RF01-02 CA-06; RF03-04 CA-02 |
| TC-REG-FLU01-004 | Límite | Medio | Valores límite (2 ejemplos) | RF01-01 CA-04, CA-10, CA-12 |
| TC-REG-FLU02-001 | Positivo | Alto | Transición de estados | RF02-03 CA-02, CA-03; RF03-04 CA-01, CA-04, CA-06; RF03-05 CA-01, CA-02, CA-06 |
| TC-REG-FLU02-002 | Límite | Alto | Valores límite (2 ejemplos) | RF02-03 CA-03, CA-09 |
| TC-REG-FLU02-003 | Negativo | Alto | Partición de equivalencia | RF02-03 CA-04, CA-10; RF03-04 CA-08 |
| TC-REG-FLU02-004 | Negativo | Medio | Partición de equivalencia (2 ejemplos) | RF02-03 CA-09, CA-15 |
| TC-REG-FLU02-005 | Negativo | Alto | Predicción de errores | RF02-03 CA-06; RF01-02 CA-05 |
| TC-REG-FLU03-001 | Positivo | Alto | Transición de estados | RF04-03 CA-03, CA-04; RF04-04 CA-03, CA-05 |
| TC-REG-FLU03-002 | Negativo | Alto | Transición de estados | RF04-04 CA-02, CA-04 |
| TC-REG-FLU03-003 | Límite | Alto | Valores límite | RF04-03 CA-08 a CA-11 |
| TC-REG-FLU03-004 | Positivo | Medio | Tabla de decisión | RF04-03 CA-16; RF03-05 CA-02, CA-06 |
| TC-REG-FLU03-005 | Límite | Medio | Valores límite | RF04-04 CA-08; RF03-04 CA-12 a CA-14 |
| TC-REG-FLU04-001 | Positivo | Alto | Transición de estados | RF02-03 CA-02; RF03-04 CA-03; RF05-03 CA-01, CA-02, CA-03, CA-05 |
| TC-REG-FLU04-002 | Positivo | Medio | Tabla de decisión | RF05-02 CA-10, CA-11; RF05-03 CA-14 |
| TC-REG-FLU04-003 | Positivo | Alto | Transición de estados | RF04-03 CA-05; RF05-03 CA-02, CA-06 |
| TC-REG-FLU04-004 | Positivo | Alto | Transición de estados | RF04-04 CA-03; RF05-03 CA-02, CA-06 |
| TC-REG-FLU04-005 | Negativo | Medio | Partición de equivalencia (2 ejemplos) | RF05-03 CA-07, CA-15 |
| TC-REG-FLU05-001 | Positivo | Alto | Partición de equivalencia | RF03-01 CA-04; RF03-02 CA-04; RF03-04 CA-01 |
| TC-REG-FLU05-002 | Positivo | Alto | Partición de equivalencia | RF05-01 CA-08; RF05-03 CA-02 |
| TC-REG-FLU05-003 | Negativo | Alto | Predicción de errores | RF04-01 CA-08; RF04-02 CA-04 |
| TC-REG-FLU05-004 | Negativo | Medio | Tabla de decisión | RF05-02 CA-04, CA-08; RF05-03 CA-14 |
| TC-REG-FLU05-005 | Negativo | Alto | Partición de equivalencia | RF04-04 CA-03; RF03-02 CA-04; RF05-01 CA-08 |
| TC-REG-FLU06-001 | Positivo | Medio | Transición de estados | RF01-01 CA-10; RF02-03 CA-02, CA-03; RF04-03 CA-03, CA-05; RF04-04 CA-03, CA-05; RF05-03 CA-01, CA-02, CA-06; RF01-03 CA-01, CA-02 |
| TC-REG-FLU07-001 | Negativo | Alto | Partición de equivalencia (3 ejemplos) | RF01-03 CA-03; RF03-04 CA-02 |
| TC-REG-FLU07-002 | Negativo | Alto | Transición de estados | RF01-03 CA-01, CA-02; RF03-04 CA-01 |
| TC-REG-FLU07-003 | Positivo | Medio | Tabla de decisión (2 ejemplos) | RF01-02 CA-07 |
| TC-REG-FLU07-004 | Negativo | Alto | Predicción de errores | RF03-04 CA-11 |
| TC-REG-FLU07-005 | Positivo | Medio | Partición de equivalencia | RF05-03 CA-01; RF03-04 CA-02 |

## Matriz de cobertura por módulo
| Módulo | Flujos que lo recorren | Criterios cubiertos |
|--------|------------------------|---------------------|
| RF-01 | FLU-01, 02, 05, 06, 07 | HU-RF01-01 CA-04, 10, 11, 12; HU-RF01-02 CA-05, 06, 07; HU-RF01-03 CA-01, 02, 03 |
| RF-02 | FLU-02, 04, 05, 06 | HU-RF02-03 CA-02, 03, 04, 06, 09, 10, 15 |
| RF-03 | FLU-01 a FLU-07 | HU-RF03-01 CA-04; HU-RF03-02 CA-04; HU-RF03-04 CA-01 a 04, 06, 08, 11 a 14; HU-RF03-05 CA-01, 02, 06 |
| RF-04 | FLU-03, 04, 05, 06 | HU-RF04-01 CA-08; HU-RF04-02 CA-04; HU-RF04-03 CA-03, 04, 05, 08 a 11, 16; HU-RF04-04 CA-02, 03, 04, 05, 08 |
| RF-05 | FLU-04, 05, 06, 07 | HU-RF05-01 CA-08; HU-RF05-02 CA-04, 08, 10, 11; HU-RF05-03 CA-01, 02, 03, 05, 06, 07, 14, 15 |
| RF-06 | Soporte (reinicio de datos con POST /api/test/reset en todos los flujos) | No tiene flujo propio |
| RNF-01 | Sin flujo E2E | Cubierto en la regresión por módulos (`--completa`) |

## Totales
- 30 casos: 13 Positivo, 13 Negativo, 4 Límite.
- Riesgo: 20 Alto, 10 Medio, 0 Bajo.
- Smoke (en 1920x1080 y 375x812): TC-REG-FLU01-001, TC-REG-FLU02-001, TC-REG-FLU04-001, TC-REG-FLU06-001.

## Pendientes
- Ningún escenario `@pendiente`.
- Sin flujo E2E por diseño: RF-06 (soporte de pruebas, API) y RNF-01 (infraestructura); HU-RF05-04 (latencia bajo carga) y HU-RF05-01/RF04-01/RF04-02 (API pura), cubiertos por la regresión por módulos.
- Precondiciones y verificaciones auxiliares por API (crear usuarios e ítems, cantidad de ítems, 403 del flujo FLU-05-003, 401 simulado en FLU-07-004) no sustituyen el recorrido por interfaz.
