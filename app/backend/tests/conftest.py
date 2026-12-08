"""Las pruebas usan el PostgreSQL de docker compose y una carpeta temporal como /uploads."""

from dataclasses import replace

import pytest
from fastapi.testclient import TestClient

from app.config import load_settings
from app.main import create_app


@pytest.fixture
def settings(tmp_path):
    return replace(load_settings(), env="development", uploads_dir=tmp_path / "uploads")


@pytest.fixture
def client(settings):
    with TestClient(create_app(settings)) as test_client:
        yield test_client
