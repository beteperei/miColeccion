# Resultado de pruebas de carga
Fecha: 2026-12-10 · URL: http://host.docker.internal:8000 (entorno local) · Equipo: Apple M5, 10 CPU, 32 GB, macOS 27.0.1 · VM de Docker: 10 CPU, 7,7 GiB · k6 v2.4.0 (imagen `grafana/k6`) · Requerimiento: RF-01 · Modo: completo

| Endpoint | Escenario | VUs | Peticiones | Req/s | Promedio | p95 | Máximo | Errores | Resultado |
|----------|-----------|-----|------------|-------|----------|-----|--------|---------|-----------|
| `POST /api/auth/register` | Humo | 1 | 26 | 0,84 | 194 ms | 197 ms | 197 ms | 0 % | Cumple |
| `POST /api/auth/register` | Carga | 50 | 5778 | 35,9 | 214 ms | 250 ms | 364 ms | 0 % | Cumple |
| `POST /api/auth/login` | Humo | 1 | 26 | 0,65 | 197 ms | 201 ms | 201 ms | 0 % | Cumple |
| `POST /api/auth/login` | Carga | 50 | 5805 | 34,4 | 208 ms | 234 ms | 343 ms | 0 % | Cumple |

Req/s es el promedio de toda la ejecución, incluidas la preparación y las rampas.

## Conclusiones
Registro y login cumplen p95 < 1000 ms y errores < 1 % con 50 usuarios virtuales. Todas las comprobaciones de código y contenido pasaron. Sin defectos.

## Limitaciones
- Ejecución local: k6, la API y la base comparten el equipo. No representa producción.
- Los umbrales y el perfil los aprobó el usuario; no figuran en RF-01 ni en RNF-01.
- La carga sostiene 50 usuarios durante 2 minutos, según los casos aprobados.
- Cada endpoint se midió por separado, no mezclados.
- No se midió el máximo de capacidad (estrés, picos o resistencia).
- Sin `POST /api/test/reset` (RF-06): la tabla `users` se vació por SQL al terminar, con autorización del usuario (5904 usuarios de prueba eliminados; los ítems se borran en cascada).

## Evidencias
`evidencias/rf_01_registro_y_autenticaci_n_de_usuarios/2026-12-10_212403/carga/`
