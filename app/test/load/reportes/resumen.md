# Resultado de pruebas de carga
Fecha: 2026-12-11 · URL: http://host.docker.internal:8000 (entorno local) · Equipo: Apple M5, 10 CPU, 32 GB, macOS 27.0.1 · k6 (imagen `grafana/k6`) · Requerimiento: RF-03 · Modo: completo

| Endpoint | Escenario | VUs | Peticiones | Req/s | Promedio | p95 | Máximo | Errores | Resultado |
|----------|-----------|-----|------------|-------|----------|-----|--------|---------|-----------|
| `GET /api/items` (listado) | Humo | 1 | 15 | 0,44 | 9 ms | 11 ms | 13 ms | 0 % | Cumple |
| `GET /api/items` (búsqueda y filtros) | Humo | 1 | 15 | 0,44 | 10 ms | 12 ms | 16 ms | 0 % | Cumple |
| `GET /api/items` (listado) | Carga | 50 | 3459 | 21,0 | 16 ms | 44 ms | 81 ms | 0 % | Cumple |
| `GET /api/items` (búsqueda y filtros) | Carga | 50 | 3437 | 20,9 | 16 ms | 43 ms | 84 ms | 0 % | Cumple |

Cada usuario tiene 100 ítems. Los dos tipos de consulta se alternan en la misma ejecución (41,9 req/s en conjunto en la carga). Req/s es el promedio de toda la ejecución, incluidas la preparación y las rampas.

## Conclusiones
El listado y la búsqueda con filtros cumplen p95 < 1000 ms y errores < 1 % con 50 usuarios virtuales. Pasaron las 20 688 comprobaciones de código, cantidad de ítems, `total_results` y métricas. Sin defectos.

## Limitaciones
- Ejecución local: k6, la API y la base comparten el equipo. No representa producción.
- Los umbrales (p95 < 1000 ms, errores < 1 %) los propuso QA y los aprobó el usuario; no figuran en RF-03 ni en RNF-01.
- Sin `seed` (RF-06), los datos se crean por API: 10 usuarios con 100 ítems sin imagen, y 50 usuarios virtuales los comparten.
- La carga sostiene 50 usuarios durante 2 minutos. No se midió estrés, picos ni resistencia.
- Al terminar, con autorización del usuario, se vació la tabla `users` por SQL (sin RF-06), con lo que se borraron los usuarios e ítems de las pruebas.

## Evidencias
`evidencias/rf_03_dashboard_privado_m_tricas_y_filtros/2026-12-11_134215/carga/` (humo) y `2026-12-11_134256/carga/` (carga).
