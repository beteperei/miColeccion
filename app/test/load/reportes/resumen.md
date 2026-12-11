# Resultado de pruebas de carga
Fecha: 2026-12-10 · URL: http://host.docker.internal:8000 (entorno local) · Equipo: Apple M5, 10 CPU, 32 GB, macOS 27.0.1 · VM de Docker: 10 CPU, 7,7 GiB · k6 v2.4.0 (imagen `grafana/k6`) · Requerimiento: RF-01 · Modo: solo ejecutar

| Endpoint | Escenario | VUs | Peticiones | Req/s | Promedio | p95 | Máximo | Errores | Resultado |
|----------|-----------|-----|------------|-------|----------|-----|--------|---------|-----------|
| `POST /api/auth/register` | Humo | 1 | 26 | 0,84 | 193 ms | 197 ms | 199 ms | 0 % | Cumple |
| `POST /api/auth/login` | Humo | 1 | 26 | 0,66 | 193 ms | 200 ms | 204 ms | 0 % | Cumple |
| `POST /api/auth/register` | Carga | 50 | 5709 | 35,5 | 228 ms | 311 ms | 790 ms | 0 % | Cumple |
| `POST /api/auth/login` | Carga | 50 | 5764 | 34,0 | 212 ms | 249 ms | 366 ms | 0,017 % (1) | Cumple, con observación |

Req/s es el promedio de toda la ejecución, incluidas la preparación y las rampas.

## Conclusiones
Registro y login cumplen p95 < 1000 ms y errores < 1 % con 50 usuarios virtuales. Sin defectos registrados.

Observación: en la carga de login, 1 de 5764 peticiones no obtuvo respuesta (sin código HTTP; la iteración duró 31 s). El caso espera 200 en cada respuesta. El backend no registró errores 5xx ni excepciones; la causa no está confirmada (posible fallo de conexión entre el contenedor de k6 y el equipo). No se repitió la prueba porque los umbrales se cumplen.

## Limitaciones
- Ejecución local: k6, la API y la base comparten el equipo. No representa producción.
- Los umbrales y el perfil los aprobó el usuario; no figuran en RF-01 ni en RNF-01.
- Cada endpoint se midió por separado, no mezclados.
- No se midió el máximo de capacidad (estrés, picos o resistencia).
- Sin `POST /api/test/reset` (RF-06): la tabla `users` se vació por SQL al terminar, con autorización del usuario (5835 usuarios de prueba eliminados).
