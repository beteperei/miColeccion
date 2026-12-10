"""Las pruebas usan el PostgreSQL de docker compose, en una base aparte (<base>_test), y una
carpeta temporal como /uploads. No tocan los datos de la aplicacion."""

from dataclasses import replace

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import text

from app.config import load_settings
from app.database import Base, build_engine
from app.main import create_app


@pytest.fixture(scope="session")
def test_database() -> str:
    """Crea la base de pruebas si no existe y devuelve su nombre."""
    base = load_settings()
    name = f"{base.postgres_db}_test"
    engine = build_engine(base)
    with engine.connect().execution_options(isolation_level="AUTOCOMMIT") as connection:
        exists = connection.execute(
            text("SELECT 1 FROM pg_database WHERE datname = :name"), {"name": name}
        ).scalar()
        if not exists:
            connection.execute(text(f'CREATE DATABASE "{name}"'))
    engine.dispose()
    return name


@pytest.fixture
def settings(tmp_path, test_database):
    settings = replace(
        load_settings(),
        env="development",
        postgres_db=test_database,
        uploads_dir=tmp_path / "uploads",
    )
    # Cada prueba empieza sin tablas; las crea el arranque de la aplicacion.
    engine = build_engine(settings)
    Base.metadata.drop_all(engine)
    engine.dispose()
    return settings


@pytest.fixture
def client(settings):
    with TestClient(create_app(settings)) as test_client:
        yield test_client
