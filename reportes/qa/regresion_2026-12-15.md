# Informe de pruebas: regresión completa (E2E + módulos) — miColeccion

| Campo | Valor |
|-------|-------|
| Requerimiento | Regresión de RNF-01 y RF-01 a RF-06 (objetivo `regresion`, modo `--completa`) |
| Fecha del informe | 2026-12-15 |
| Versión probada | commit `36e7a90` + cambios de la regresión sin confirmar (pruebas E2E, `playwright.config.ts`) · `app/` sin cambios respecto de HEAD en el código de la aplicación (solo cambió `app/test/functional/`) |
| Entorno | Local: web http://localhost:5173, API http://localhost:8000, Docker 29.6.2 (Compose), macOS (Darwin), `ALLOW_DB_TRUNCATE=1` |
| Herramientas | Playwright 1.65.2 con Chromium 159.0.8154.6; pytest con httpx (Python 3.9.6, pytest en el venv de `app/test/api/.venv`); k6 en contenedor `grafana/k6` (versión No disponible) |
| Estado general | Aprobada (regresión completa) |
| Decisión Go/No-Go recomendada | GO CONDICIONADO (RNF-01 sin pruebas automatizadas; carga solo smoke con 1 VU en entorno local; sin defectos abiertos). Ver `../tecnico/regresion_2026-12-15.pdf` y `../negocio/regresion_2026-12-15.pptx` |

## 1. Resumen
Se ejecutó la regresión E2E de 7 flujos (30 casos, 43 tests) y la regresión por módulos (API y carga smoke) de RNF-01 y RF-01 a RF-06. Todos los casos ejecutados aprobaron en la ejecución de referencia, y la regresión E2E se repitió una vez con el mismo resultado. No se encontraron defectos de la aplicación. Dos ejecuciones E2E previas fallaron (5 de 43 tests) por un error de las pruebas, corregido. RNF-01 no tiene pruebas automatizadas y RF-06 no tiene carga: se informan como no ejecutadas.

| Fase | Diseñados | Ejecutados | Aprobados | Fallidos | Omitidos | % de defectos | Estado |
|------|-----------|-----------|-----------|----------|----------|---------------|--------|
| E2E funcional (casos) | 30 | 30 | 30 | 0 | 0 | 0.0 % (0 de 30) | Aprobada |
| E2E funcional (tests) | 43 | 43 | 43 | 0 | 0 | 0.0 % (0 de 43) | Aprobada |
| API por módulo | 524 | 524 | 524 | 0 | 0 | 0.0 % (0 de 524) | Aprobada |
| Carga smoke | 6 scripts | 6 | 6 | 0 | 0 | 0.0 % (0 de 6) | Aprobada |
| **Total (casos E2E + pruebas API + scripts de carga)** | 560 | 560 | 560 | 0 | 0 | 0.0 % (0 de 560) | Aprobada |

Los casos se cuentan una vez por ID aunque corran en varios viewports o con varios datos. «Diseñados» de API es el número de pruebas ejecutadas en cada módulo (el diseño original de cada requerimiento no se reevalúa aquí).

## 2. Métricas
| Métrica | Valor | Base | Comentario |
|---------|-------|------|------------|
| Ejecución E2E | 100.0 % | 30 de 30 casos | Todos los casos diseñados se ejecutaron |
| Aprobación E2E | 100.0 % | 30 de 30 casos (43 de 43 tests) | Ejecución de referencia |
| Aprobación API | 100.0 % | 524 de 524 | 7 requerimientos, 5 con carga |
| Aprobación carga smoke | 100.0 % | 6 de 6 scripts | |
| Aprobación total | 100.0 % | 560 de 560 | |
| % de defectos | 0.0 % | 0 de 560 | |
| Omitidos | 0.0 % | 0 de 30 casos E2E | Sin omitidos |
| Defectos distintos | 0 | - | Sin defectos de la aplicación (0 casos fallidos por defecto) |
| Falsos fallos | 100.0 % de los fallos | 5 de 5 fallos (1 causa: valor esperado erróneo de `metric-total-items`) | Ejecuciones `2026-12-15_213046` y `2026-12-15_213210` |
| Cobertura de criterios (E2E) | No disponible (cifra global) | Criterios cubiertos por módulo en la sección 8 | No se calculó el total de criterios del proyecto en este informe |
| Automatización E2E | 100.0 % | 30 de 30 casos | Sin `@pendiente` |
| Estabilidad E2E | 100.0 % | 2 de 2 ejecuciones completas coinciden (`2026-12-15_213330` y `2026-12-15_213410`) | Sin casos intermitentes |
| Duración E2E | 36.0 s | ejecución de referencia, 43 tests | 35.8 s en la repetición |
| Duración API | 203.9 s | suma de los 6 módulos con API (pytest) | Sin ejecución de RNF-01 |
| Compatibilidad | Chromium 159.0.8154.6 en 1920x1080 (39 tests) y 375x812 (4 tests smoke) | | Otros navegadores: No aplica (el alcance es Chromium) |
| Reproceso | 3 ejecuciones E2E hasta la primera pasada completa | `213046` (falló), `213210` (falló), `213330` (aprobó) | |

Los 5 casos E2E más lentos (suma de sus variantes):

| Caso | Duración |
|------|----------|
| TC-REG-FLU02-001 | 3.1 s |
| TC-REG-FLU06-001 | 2.3 s |
| TC-REG-FLU01-003 | 2.2 s |
| TC-REG-FLU01-001 | 2.0 s |
| TC-REG-FLU02-002 | 2.0 s |

## 3. Historial de ejecuciones
| Ejecución | Fecha | Commit | Fases | Resultado | Motivo / observación | Evidencias |
|-----------|-------|--------|-------|-----------|----------------------|------------|
| regresion/2026-12-15_213046 | 2026-12-15 21:30:46 | 36e7a90 | E2E | Fallida (38 de 43) | Error de prueba: `metric-total-items` se esperaba como número de ítems; es la suma de cantidades (HU-RF03-02 CA-01). Corregido | [resumen](../../evidencias/regresion/2026-12-15_213046/resumen.txt) |
| regresion/2026-12-15_213210 | 2026-12-15 21:32:10 | 36e7a90 | E2E | Fallida (38 de 43) | Repetición lanzada antes de completar la corrección | [resumen](../../evidencias/regresion/2026-12-15_213210/resumen.txt) |
| regresion/2026-12-15_213330 | 2026-12-15 21:33:30 | 36e7a90 | E2E | Aprobada (43 de 43) | Primera pasada completa; confirma estabilidad | [resumen](../../evidencias/regresion/2026-12-15_213330/resumen.txt) |
| **regresion/2026-12-15_213410 (referencia E2E)** | 2026-12-15 21:34:10 | 36e7a90 | E2E | Aprobada (43 de 43) | Ejecución de referencia | [resumen](../../evidencias/regresion/2026-12-15_213410/resumen.txt) |
| **rnf_01_arquitectura_infraestructura_y_calidad/2026-12-15_213829 (referencia módulo)** | 2026-12-15 | 36e7a90 | - | No ejecutada | Sin pruebas | [resumen](../../evidencias/rnf_01_arquitectura_infraestructura_y_calidad/2026-12-15_213829/resumen.txt) |
| **rf_06_endpoints_de_soporte_para_automatizaci_n_qa/2026-12-15_213833 (referencia módulo)** | 2026-12-15 | 36e7a90 | API | Aprobada |  | [resumen](../../evidencias/rf_06_endpoints_de_soporte_para_automatizaci_n_qa/2026-12-15_213833/resumen.txt) |
| **rf_01_registro_y_autenticaci_n_de_usuarios/2026-12-15_213901 (referencia módulo)** | 2026-12-15 | 36e7a90 | API y carga smoke | Aprobada |  | [resumen](../../evidencias/rf_01_registro_y_autenticaci_n_de_usuarios/2026-12-15_213901/resumen.txt) |
| **rf_02_creaci_n_de_tems_y_subida_de_im_genes/2026-12-15_214054 (referencia módulo)** | 2026-12-15 | 36e7a90 | API y carga smoke | Aprobada |  | [resumen](../../evidencias/rf_02_creaci_n_de_tems_y_subida_de_im_genes/2026-12-15_214054/resumen.txt) |
| **rf_03_dashboard_privado_m_tricas_y_filtros/2026-12-15_214246 (referencia módulo)** | 2026-12-15 | 36e7a90 | API y carga smoke | Aprobada |  | [resumen](../../evidencias/rf_03_dashboard_privado_m_tricas_y_filtros/2026-12-15_214246/resumen.txt) |
| **rf_04_edici_n_y_eliminaci_n_de_tems/2026-12-15_214345 (referencia módulo)** | 2026-12-15 | 36e7a90 | API y carga smoke | Aprobada |  | [resumen](../../evidencias/rf_04_edici_n_y_eliminaci_n_de_tems/2026-12-15_214345/resumen.txt) |
| **rf_05_vitrina_p_blica_showcase/2026-12-15_214502 (referencia módulo)** | 2026-12-15 | 36e7a90 | API y carga smoke | Aprobada |  | [resumen](../../evidencias/rf_05_vitrina_p_blica_showcase/2026-12-15_214502/resumen.txt) |

Existen además ejecuciones previas de cada módulo anteriores a esta regresión (por ejemplo `rf_06.../2026-12-15_194414`); no se usan como referencia.

## 4. Pruebas de API (regresión por módulos)
### Resultado
Las pruebas de API de cada requerimiento se ejecutaron con `app/test/run-tests.sh <requerimiento> --solo api,carga -y`. Detalle por módulo (ejecución de referencia):

| Requerimiento | Ejecutados | Aprobados | Fallidos | Omitidos | Duración | Evidencia |
|---------------|-----------|-----------|----------|----------|----------|-----------|
| RNF-01 | 0 | 0 | 0 | 0 | No aplica | No hay pruebas de API para este requerimiento (`2026-12-15_213829/resumen.txt`) |
| RF-06 | 55 | 55 | 0 | 0 | 23.8 s | [resultados.xml](../../evidencias/rf_06_endpoints_de_soporte_para_automatizaci_n_qa/2026-12-15_213833/api/resultados.xml) |
| RF-01 | 125 | 125 | 0 | 0 | 37.5 s | [resultados.xml](../../evidencias/rf_01_registro_y_autenticaci_n_de_usuarios/2026-12-15_213901/api/resultados.xml) |
| RF-02 | 135 | 135 | 0 | 0 | 68.6 s | [resultados.xml](../../evidencias/rf_02_creaci_n_de_tems_y_subida_de_im_genes/2026-12-15_214054/api/resultados.xml) |
| RF-03 | 90 | 90 | 0 | 0 | 20.5 s | [resultados.xml](../../evidencias/rf_03_dashboard_privado_m_tricas_y_filtros/2026-12-15_214246/api/resultados.xml) |
| RF-04 | 67 | 67 | 0 | 0 | 39.8 s | [resultados.xml](../../evidencias/rf_04_edici_n_y_eliminaci_n_de_tems/2026-12-15_214345/api/resultados.xml) |
| RF-05 | 52 | 52 | 0 | 0 | 13.8 s | [resultados.xml](../../evidencias/rf_05_vitrina_p_blica_showcase/2026-12-15_214502/api/resultados.xml) |

### Detalle por caso
El detalle caso por caso de cada módulo está en el `resultados.xml` enlazado y en los informes de cada requerimiento; esta regresión solo verifica que la suite del módulo siga aprobando. Detalle por ID: No disponible en este informe.
### Condiciones de la ejecución
Cada ejecución reinicia datos (borrado de usuarios de la base local autorizado por el usuario, `-y`).

## 5. Pruebas funcionales (E2E)
### Resultado
30 casos en 7 flujos, 43 tests: 39 en 1920x1080 y 4 smoke en 375x812. Todos aprobados en la ejecución de referencia.

### Detalle por caso
| ID del caso | Título | Tests (variantes) | Viewports | Resultado | Duración | Evidencia |
|-------------|--------|-------------------|-----------|-----------|----------|-----------|
| TC-REG-FLU01-001 | Registrar una cuenta, cerrar sesión e iniciar sesión llega al dashboard vacío | 2 | 1920x1080, 375x812 | Aprobado | 2.0 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU01-002 | Rechazar un registro duplicado y conservar la cuenta original operativa | 1 | 1920x1080 | Aprobado | 1.2 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU01-003 | Rechazar credenciales incorrectas sin dar acceso al dashboard | 3 | 1920x1080 | Aprobado | 2.2 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU01-004 | Registrar usernames en el límite de longitud y acceder al dashboard | 2 | 1920x1080 | Aprobado | 1.3 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU02-001 | Crear dos ítems con imagen y ver tarjetas, métricas y filtros actualizados | 2 | 1920x1080, 375x812 | Aprobado | 3.1 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU02-002 | Aceptar o descartar imágenes en el límite de 5 MB | 2 | 1920x1080 | Aprobado | 2.0 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU02-003 | Rechazar un precio negativo sin crear el ítem y guardar tras corregirlo | 1 | 1920x1080 | Aprobado | 0.8 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU02-004 | Descartar un archivo no permitido y guardar el ítem con la imagen por defecto | 2 | 1920x1080 | Aprobado | 1.3 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU02-005 | Una sesión vencida con el formulario abierto redirige a /login sin crear el ítem | 1 | 1920x1080 | Aprobado | 1.1 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU03-001 | Editar la cantidad de un ítem y luego eliminarlo actualiza tarjeta y métricas | 1 | 1920x1080 | Aprobado | 0.7 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU03-002 | Cancelar la eliminación conserva el ítem y las métricas | 1 | 1920x1080 | Aprobado | 0.6 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU03-003 | Guardar cantidad 0 pide confirmación; cancelar conserva el ítem y confirmar lo elimina | 1 | 1920x1080 | Aprobado | 0.7 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU03-004 | Editar con un filtro de categoría activo conserva el filtro y recalcula las métricas | 1 | 1920x1080 | Aprobado | 0.7 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU03-005 | Eliminar el único ítem de la página 2 vuelve a la página 1 | 1 | 1920x1080 | Aprobado | 0.7 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU04-001 | Un ítem público aparece en la vitrina sin precio y uno privado no aparece | 2 | 1920x1080, 375x812 | Aprobado | 1.9 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU04-002 | Desactivar la cantidad en el dashboard la oculta en la vitrina y reactivarla la muestra | 1 | 1920x1080 | Aprobado | 0.7 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU04-003 | Cambiar un ítem entre privado y público lo agrega y lo retira de la vitrina | 1 | 1920x1080 | Aprobado | 0.9 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU04-004 | Eliminar un ítem público lo retira de la vitrina | 1 | 1920x1080 | Aprobado | 0.7 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU04-005 | La vitrina distingue usuarios inexistentes y normaliza mayúsculas en la URL | 2 | 1920x1080 | Aprobado | 0.9 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU05-001 | Cada usuario ve solo sus ítems y sus métricas en su dashboard | 1 | 1920x1080 | Aprobado | 1.2 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU05-002 | La vitrina de cada usuario muestra solo sus ítems públicos | 1 | 1920x1080 | Aprobado | 0.7 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU05-003 | Un usuario no puede modificar ni eliminar el ítem de otro | 1 | 1920x1080 | Aprobado | 1.1 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU05-004 | Desactivar la cantidad de un usuario no afecta la vitrina de otro | 1 | 1920x1080 | Aprobado | 0.7 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU05-005 | Eliminar el ítem de un usuario no altera las métricas ni la vitrina de otro | 1 | 1920x1080 | Aprobado | 1.1 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU06-001 | Registro, creación, edición, publicación, eliminación y cierre de sesión | 2 | 1920x1080, 375x812 | Aprobado | 2.3 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU07-001 | Acceder a /dashboard sin sesión válida redirige a /login | 3 | 1920x1080 | Aprobado | 1.4 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU07-002 | Tras cerrar sesión no se accede al dashboard y un nuevo inicio de sesión recupera los datos | 1 | 1920x1080 | Aprobado | 0.9 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU07-003 | Un usuario con sesión es redirigido al dashboard desde /login | 2 | 1920x1080 | Aprobado | 0.9 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU07-004 | Si la API rechaza con 401 el token guardado se cierra la sesión | 1 | 1920x1080 | Aprobado | 0.5 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |
| TC-REG-FLU07-005 | La vitrina es pública pero el dashboard es privado para el mismo visitante sin sesión | 1 | 1920x1080 | Aprobado | 0.5 s | [html](../../evidencias/regresion/2026-12-15_213410/funcionales/html/index.html) |

Los tests por ID suman 43. Capturas y trazas de cada test aprobado: `../../evidencias/regresion/2026-12-15_213410/funcionales/capturas_y_trazas/` (una carpeta por test, con `test-finished-1.png` y `trace.zip`).

### Condiciones de la ejecución
Reinicio con `POST /api/test/reset` o vaciado de `users` (mecanismo de los fixtures existentes), un solo worker, sin reintentos. Acciones auxiliares por API: precondiciones de datos, 403 de FLU-05-003 y verificaciones del servidor. FLU-07-004 simula el 401 por interceptación de red; FLU-02-005 reemplaza el token por uno vencido.

## 6. Pruebas de carga (smoke, regresión por módulos)
### Escenarios
| Endpoint | Escenario | VUs | Peticiones | Req/s | Media | p95 | Máx | Errores | Umbral | Resultado |
|----------|-----------|-----|-----------|-------|-------|-----|-----|---------|--------|-----------|
| RF-01 login | smoke | 1 | 77 | 2.0 | 170.2 ms | 194.6 ms | 195.4 ms | 0.00 % | p95<1000 ms, errores <1 % | Aprobado ([json](../../evidencias/rf_01_registro_y_autenticaci_n_de_usuarios/2026-12-15_213901/carga/login-smoke.json), [log](../../evidencias/rf_01_registro_y_autenticaci_n_de_usuarios/2026-12-15_213901/carga/login-smoke.log)) |
| RF-01 register | smoke | 1 | 27 | 0.9 | 186.2 ms | 195.8 ms | 196.3 ms | 0.00 % | p95<1000 ms, errores <1 % | Aprobado ([json](../../evidencias/rf_01_registro_y_autenticaci_n_de_usuarios/2026-12-15_213901/carga/register-smoke.json), [log](../../evidencias/rf_01_registro_y_autenticaci_n_de_usuarios/2026-12-15_213901/carga/register-smoke.log)) |
| RF-02 items | smoke | 1 | 81 | 2.1 | 104.3 ms | 165.0 ms | 189.5 ms | 0.00 % | p95<1000 ms, errores <1 % | Aprobado ([json](../../evidencias/rf_02_creaci_n_de_tems_y_subida_de_im_genes/2026-12-15_214054/carga/items-smoke.json), [log](../../evidencias/rf_02_creaci_n_de_tems_y_subida_de_im_genes/2026-12-15_214054/carga/items-smoke.log)) |
| RF-03 inventario | smoke | 1 | 1051 | 31.0 | 11.6 ms | 16.3 ms | 176.3 ms | 0.00 % | p95<1000 ms, errores <1 % | Aprobado ([json](../../evidencias/rf_03_dashboard_privado_m_tricas_y_filtros/2026-12-15_214246/carga/inventario-smoke.json), [log](../../evidencias/rf_03_dashboard_privado_m_tricas_y_filtros/2026-12-15_214246/carga/inventario-smoke.log)) |
| RF-04 edicion_eliminacion | smoke | 1 | 101 | 3.1 | 22.6 ms | 162.5 ms | 179.3 ms | 0.00 % | p95<1000 ms, errores <1 % | Aprobado ([json](../../evidencias/rf_04_edici_n_y_eliminaci_n_de_tems/2026-12-15_214345/carga/edicion_eliminacion-smoke.json), [log](../../evidencias/rf_04_edici_n_y_eliminaci_n_de_tems/2026-12-15_214345/carga/edicion_eliminacion-smoke.log)) |
| RF-05 showcase | smoke | 1 | 134 | 4.4 | 11.4 ms | 19.7 ms | 173.0 ms | 0.00 % | p95<300 ms, errores <1 % | Aprobado ([json](../../evidencias/rf_05_vitrina_p_blica_showcase/2026-12-15_214502/carga/showcase-smoke.json), [log](../../evidencias/rf_05_vitrina_p_blica_showcase/2026-12-15_214502/carga/showcase-smoke.log)) |

### Análisis
Todos los umbrales se cumplen. Las cifras de p95 de la tabla vienen del JSON de k6 (`http_req_duration` global del script); el `.log` de cada script informa el p95 de la métrica etiquetada por endpoint, que puede diferir ligeramente. Los umbrales son los que imprime cada `.log` de k6; su documento de origen no se verificó en este informe. Smoke con 1 VU en entorno local: no representa carga de producción.
### Evidencias
Los JSON y logs de k6 están enlazados en la tabla. RNF-01 y RF-06 no tienen casos de carga.

## 7. Fallos y defectos
### Defectos
No se registraron defectos de la aplicación.

### Fallos que no son defectos
| Caso | Ejecución | Causa | Corrección | Repetición |
|------|-----------|-------|------------|------------|
| TC-REG-FLU02-001 (escritorio y móvil) | 2026-12-15_213046 y 2026-12-15_213210 | Esperaba `metric-total-items` = 2 y la métrica suma cantidades = 4 | Valor esperado cambiado a 4 | Aprobó en 213330 y 213410 |
| TC-REG-FLU03-001 | ídem | Esperaba 1; obtuvo 5 | Esperado 5 | ídem |
| TC-REG-FLU03-002 | ídem | Esperaba 1; obtuvo 2 | Esperado 2 | ídem |
| TC-REG-FLU03-004 | ídem | Esperaba 2; obtuvo 6 | Esperado 6 | ídem |

### Análisis de cada fallo
Los cuatro casos fallaron en la aserción de `metric-total-items`. Observado: el valor mostrado es la suma de `quantity` de todos los ítems. Según HU-RF03-02 CA-01 (`total_items` = 5 con cantidades 3 y 2), el comportamiento de la aplicación es el correcto; el error fue del diseño de la prueba. Los casos y `.feature` se corrigieron. Evidencia del primer fallo:

![FLU-02-001 escritorio](../../evidencias/regresion/2026-12-15_213046/funcionales/capturas_y_trazas/regresion-FLU-02-TC-REG-FL-943d9-icas-y-filtros-actualizados-chromium-desktop/test-failed-1.png)
![FLU-03-001](../../evidencias/regresion/2026-12-15_213046/funcionales/capturas_y_trazas/regresion-FLU-03-TC-REG-FL-0921a-ctualiza-tarjeta-y-métricas-chromium-desktop/test-failed-1.png)
![FLU-03-002](../../evidencias/regresion/2026-12-15_213046/funcionales/capturas_y_trazas/regresion-FLU-03-TC-REG-FL-9bb05-erva-el-ítem-y-las-métricas-chromium-desktop/test-failed-1.png)
![FLU-03-004](../../evidencias/regresion/2026-12-15_213046/funcionales/capturas_y_trazas/regresion-FLU-03-TC-REG-FL-f2d8a-ro-y-recalcula-las-métricas-chromium-desktop/test-failed-1.png)

## 8. Cobertura y trazabilidad
Matriz por módulo (de `casos_de_prueba/regresion/resumen.md`; todos los casos aprobaron):

| Módulo | Flujos que lo recorren | Criterios cubiertos | Resultado |
|--------|------------------------|---------------------|-----------|
| RF-01 | FLU-01, 02, 05, 06, 07 | HU-RF01-01 CA-04, 10, 11, 12; HU-RF01-02 CA-05, 06, 07; HU-RF01-03 CA-01, 02, 03 | Aprobado |
| RF-02 | FLU-02, 04, 05, 06 | HU-RF02-03 CA-02, 03, 04, 06, 09, 10, 15 | Aprobado |
| RF-03 | FLU-01 a FLU-07 | HU-RF03-01 CA-04; HU-RF03-02 CA-04; HU-RF03-04 CA-01 a 04, 06, 08, 11 a 14; HU-RF03-05 CA-01, 02, 06 | Aprobado |
| RF-04 | FLU-03, 04, 05, 06 | HU-RF04-01 CA-08; HU-RF04-02 CA-04; HU-RF04-03 CA-03, 04, 05, 08 a 11, 16; HU-RF04-04 CA-02, 03, 04, 05, 08 | Aprobado |
| RF-05 | FLU-04, 05, 06, 07 | HU-RF05-01 CA-08; HU-RF05-02 CA-04, 08, 10, 11; HU-RF05-03 CA-01, 02, 03, 05, 06, 07, 14, 15 | Aprobado |
| RF-06 | Soporte de reinicio de datos | Sin flujo propio; API ejecutada en la regresión por módulos | Aprobado (API) |
| RNF-01 | Sin flujo E2E | Sin pruebas automatizadas | No ejecutada |

La trazabilidad por criterio de cada requerimiento (API y carga) está en los informes por requerimiento; aquí no se repite.

## 9. Pruebas no ejecutadas o no automatizadas
| Elemento | Motivo | Quién resuelve |
|----------|--------|----------------|
| RNF-01 (API y carga) | No hay pruebas automatizadas para este requerimiento (`resumen.txt`: NO EJECUTADA) | QA automatizador, si se decide cubrirlo |
| RF-06 (carga) | No hay casos de carga | QA automatizador, si aplica |
| Carga `load` (no smoke) | Solo se aprobó el escenario smoke | Usuario |

Todos los casos E2E están automatizados; ninguno `@pendiente`.

## 10. Limitaciones y riesgos
- Entorno local, un solo navegador (Chromium) y carga smoke con 1 VU: no hay evidencia de comportamiento bajo carga real.
- El commit probado (`36e7a90`) no incluye las pruebas de regresión, que están sin confirmar en git.
- Los casos E2E usan la API como apoyo para precondiciones, el 403 de FLU-05-003 y verificaciones.
- RNF-01 sin pruebas automatizadas.

## 11. Pendientes y recomendaciones
1. Confirmar en git los casos y pruebas de regresión.
2. Decidir si se automatiza RNF-01 y los casos de carga de RF-06.
3. Ejecutar la carga `load` antes de un pase a producción.
4. Valorar ejecutar la regresión en otros navegadores.

## 12. Cómo reproducir
Prerrequisitos: Docker con la aplicación y la base locales, dependencias instaladas por `run-tests.sh`.
```
app/test/run-tests.sh regresion --solo funcionales -y
app/test/run-tests.sh <requerimiento> --solo api,carga -y   # rnf_01, rf_06, rf_01 ... rf_05
```
El script borra los usuarios de la base local; el flag `-y` confirma ese borrado.

## 13. Fórmulas y fuentes
- Aprobación = aprobados ÷ ejecutados; % de defectos = fallidos ÷ ejecutados; estabilidad = ejecuciones con el mismo resultado ÷ ejecuciones.
- Fuentes: [E2E resultados.xml](../../evidencias/regresion/2026-12-15_213410/funcionales/resultados.xml), [reporte de regresión](../../evidencias/regresion/reporte_regresion_2026-12-15_213410.md), `resultados.xml` y JSON de k6 por módulo enlazados arriba, [casos]( ../../casos_de_prueba/regresion/resumen.md).

Módulos ejecutados (ejecución de referencia):

| Módulo | Ejecución | Fases |
|--------|-----------|-------|
| RNF-01 | [2026-12-15_213829](../../evidencias/rnf_01_arquitectura_infraestructura_y_calidad/2026-12-15_213829/resumen.txt) | - |
| RF-06 | [2026-12-15_213833](../../evidencias/rf_06_endpoints_de_soporte_para_automatizaci_n_qa/2026-12-15_213833/resumen.txt) | API |
| RF-01 | [2026-12-15_213901](../../evidencias/rf_01_registro_y_autenticaci_n_de_usuarios/2026-12-15_213901/resumen.txt) | API y carga |
| RF-02 | [2026-12-15_214054](../../evidencias/rf_02_creaci_n_de_tems_y_subida_de_im_genes/2026-12-15_214054/resumen.txt) | API y carga |
| RF-03 | [2026-12-15_214246](../../evidencias/rf_03_dashboard_privado_m_tricas_y_filtros/2026-12-15_214246/resumen.txt) | API y carga |
| RF-04 | [2026-12-15_214345](../../evidencias/rf_04_edici_n_y_eliminaci_n_de_tems/2026-12-15_214345/resumen.txt) | API y carga |
| RF-05 | [2026-12-15_214502](../../evidencias/rf_05_vitrina_p_blica_showcase/2026-12-15_214502/resumen.txt) | API y carga |
