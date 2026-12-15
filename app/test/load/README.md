# Pruebas de carga (k6)

Requisitos: la aplicación levantada (`cd app && docker compose up --build -d`) y `k6` o su imagen Docker.

```bash
cd app/test/load
k6 run -e SCENARIO=smoke --summary-export=reportes/register-smoke.json scripts/register.js
k6 run -e SCENARIO=load  --summary-export=reportes/register-load.json  scripts/register.js
```

Con Docker:

```bash
docker run --rm -v "$PWD:/load" -w /load grafana/k6 run -e SCENARIO=smoke \
  -e BASE_URL=http://host.docker.internal:8000 \
  --summary-export=reportes/register-smoke.json scripts/register.js
```

Cambia `register` por `login`, `items` (`POST /api/items`) `inventario` (`GET /api/items`) o `edicion_eliminacion` (`PUT` y `DELETE /api/items/{id}`, RF-04; incluye p99 propuesto < 2000 ms) para los demás endpoints. Ejecuta primero `smoke` y no lances dos scripts a la vez.

Umbrales (aprobados por el usuario, no están en los requerimientos): p95 < 1000 ms y errores < 1 %.

**Aviso:** las pruebas crean miles de usuarios y no los borran (`POST /api/test/reset` llega con RF-06).
Usar solo en un entorno local de pruebas.
