# Pruebas de API

Requisitos: Python 3.9+, Docker Compose y la aplicación levantada (`cd app && docker compose up --build -d`).

```bash
cd app/test/api
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
ALLOW_DB_TRUNCATE=1 pytest --junitxml=reportes/resultados.xml
```

**Aviso:** cada prueba borra los usuarios de la base. Usar solo en un entorno local de pruebas.
Mientras no exista `POST /api/test/reset` (RF-06), el borrado se hace por SQL y requiere `ALLOW_DB_TRUNCATE=1`.
Las pruebas consultan la base con `docker compose exec db psql`. Ejecutar sin paralelismo.

La configuración se lee de variables de entorno; ver `.env.example` (para cargarlo: `set -a; . ./.env; set +a`).
Filtros por marcador: `pytest -m smoke`.
