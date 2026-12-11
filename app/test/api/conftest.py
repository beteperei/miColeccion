import httpx
import pytest

import config
from assertions import assert_status
from clients import auth, soporte
from data.users import user
from schemas import auth as schemas


@pytest.fixture(scope="session")
def client():
    with httpx.Client(base_url=config.BASE_URL, timeout=30) as http:
        try:
            soporte.check_available(http)
        except httpx.HTTPError as error:
            pytest.exit(f"La API no responde en {config.BASE_URL}: {error}", returncode=2)
        yield http


@pytest.fixture(autouse=True)
def clean_db(client):
    """Cada prueba empieza sin usuarios."""
    try:
        soporte.reset(client)
    except RuntimeError as error:
        pytest.exit(str(error), returncode=2)


@pytest.fixture
def create_user(client, clean_db):
    """Registra un usuario como precondicion y devuelve el cuerpo del 201."""
    def create(**changes) -> dict:
        return assert_status(auth.register(client, user(**changes)), 201, schemas.REGISTER_201)

    return create


@pytest.fixture
def ana(create_user) -> dict:
    return create_user()


@pytest.fixture
def token(ana) -> str:
    return ana["access_token"]
