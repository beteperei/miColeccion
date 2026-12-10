# Resultado de pruebas de carga
Fecha: 2026-12-10 · URL: http://host.docker.internal:8000 (entorno local) · Equipo: Apple M5, 10 CPU, 32 GB, macOS 27.0.1 · VM de Docker: 10 CPU, 7,7 GiB · k6 v2.4.0 (imagen `grafana/k6`) · Requerimiento: RF-01

| Endpoint | Escenario | VUs | Peticiones | Req/s | Promedio | p95 | Máximo | Errores | Resultado |
|----------|-----------|-----|------------|-------|----------|-----|--------|---------|-----------|
| `POST /api/auth/register` | Humo | 1 | 26 | 0,84 | 192 ms | 195 ms | 195 ms | 0 % | Cumple |
| `POST /api/auth/login` | Humo | 1 | 26 | 0,66 | 191 ms | 196 ms | 198 ms | 0 % | Cumple |
| `POST /api/auth/register` | Carga | 50 | 5808 | 36,1 | 208 ms | 236 ms | 330 ms | 0 % | Cumple |
| `POST /api/auth/login` | Carga | 50 | 5787 | 34,3 | 205 ms | 234 ms | 376 ms | 0 % | Cumple |

Req/s es el promedio de toda la ejecución, incluidas la preparación y las rampas.

## Conclusiones
Registro y login cumplen p95 < 1000 ms y errores < 1 % con 50 usuarios virtuales (30 s de subida, 2 min sostenidos, 10 s de bajada y 1 s de pausa). Todas las respuestas tuvieron el código y el contenido esperados. Sin defectos.

## Limitaciones
- Ejecución local: k6, la API y la base comparten el equipo. No representa producción.
- Los umbrales y el perfil los aprobó el usuario; no figuran en RF-01 ni en RNF-01.
- Cada endpoint se midió por separado, no mezclados.
- No se midió el máximo de capacidad (estrés, picos o resistencia).
- Sin `POST /api/test/reset` (RF-06): la tabla `users` se vació por SQL antes y después, con autorización del usuario (5934 usuarios de prueba eliminados).
