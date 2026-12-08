"""Configuracion leida de variables de entorno."""

import os
from collections.abc import Mapping
from dataclasses import dataclass, field
from pathlib import Path

from sqlalchemy import URL

# Debe coincidir con el valor por defecto de JWT_SECRET en docker-compose.yml.
DEV_JWT_SECRET = "dev-only-jwt-secret-no-usar-en-produccion"


class ConfigError(RuntimeError):
    """Configuracion que impide arrancar la aplicacion."""


@dataclass(frozen=True)
class Settings:
    env: str
    jwt_secret: str = field(repr=False)
    postgres_user: str
    postgres_password: str = field(repr=False)
    postgres_db: str
    postgres_host: str
    postgres_port: int
    uploads_dir: Path

    @property
    def is_production(self) -> bool:
        return self.env == "production"

    @property
    def database_url(self) -> URL:
        return URL.create(
            "postgresql+psycopg",
            username=self.postgres_user,
            password=self.postgres_password,
            host=self.postgres_host,
            port=self.postgres_port,
            database=self.postgres_db,
        )


def load_settings(environ: Mapping[str, str] = os.environ) -> Settings:
    settings = Settings(
        env=environ.get("ENV", "development"),
        jwt_secret=environ.get("JWT_SECRET", ""),
        postgres_user=environ.get("POSTGRES_USER", "micoleccion"),
        postgres_password=environ.get("POSTGRES_PASSWORD", "micoleccion"),
        postgres_db=environ.get("POSTGRES_DB", "micoleccion"),
        postgres_host=environ.get("POSTGRES_HOST", "db"),
        postgres_port=int(environ.get("POSTGRES_PORT", "5432")),
        uploads_dir=Path(environ.get("UPLOADS_DIR", "/uploads")),
    )
    secret_undefined = (
        not settings.jwt_secret.strip() or settings.jwt_secret == DEV_JWT_SECRET
    )
    if settings.is_production and secret_undefined:
        raise ConfigError("Con ENV=production se debe definir JWT_SECRET.")
    return settings
