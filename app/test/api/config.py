"""Configuracion de las pruebas, leida de variables de entorno."""

import os
from pathlib import Path
from urllib.parse import urlsplit

BASE_URL = os.environ.get("BASE_URL", "http://localhost:8000").rstrip("/")
JWT_SECRET = os.environ.get("JWT_SECRET", "dev-only-jwt-secret-no-usar-en-produccion")
POSTGRES_USER = os.environ.get("POSTGRES_USER", "micoleccion")
POSTGRES_DB = os.environ.get("POSTGRES_DB", "micoleccion")
ALLOW_DB_TRUNCATE = os.environ.get("ALLOW_DB_TRUNCATE") == "1"
COMPOSE_FILE = Path(__file__).resolve().parents[2] / "docker-compose.yml"
IS_LOCAL = urlsplit(BASE_URL).hostname in {"localhost", "127.0.0.1", "::1"}
FRONTEND_URL = os.environ.get("FRONTEND_URL", "http://localhost:5173").rstrip("/")
