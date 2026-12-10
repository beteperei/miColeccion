# Pruebas funcionales (Playwright)

Requisitos: Node 22+, Docker Compose y la aplicación levantada (`cd app && docker compose up --build -d`).

```bash
cd app/test/functional
npm install
npx playwright install chromium
ALLOW_DB_TRUNCATE=1 npx playwright test
```

**Aviso:** cada prueba borra los usuarios de la base. Usar solo en un entorno local de pruebas.
Mientras no exista `POST /api/test/reset` (RF-06), el borrado se hace por SQL y requiere `ALLOW_DB_TRUNCATE=1`.

Se ejecuta en Chromium a `1920x1080` y `375x812`, con un solo worker. Los casos `@viewport` corren una vez.
Reportes en `reportes/` (`resultados.xml`, `html/` y `evidencias/` al fallar).
La configuración se lee de variables de entorno; ver `.env.example`. Filtro: `npx playwright test --grep @smoke`.
