"""HU-RF06-03: health. Casos en casos_de_prueba/.../api/HU-RF06-03.feature."""

import pytest

from assertions import assert_status
from clients import soporte
from schemas import soporte as schemas

pytestmark = pytest.mark.api


def apply(*names):
    def decorate(test):
        for name in names:
            test = getattr(pytest.mark, name)(test)
        return test

    return decorate


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF06_03_001_servicio_sano(client):
    assert assert_status(soporte.health(client), 200, schemas.HEALTH_200) == {"status": "ok", "database": "connected"}


@apply("happy_path", "regresion", "riesgo_alto")
@pytest.mark.parametrize("env", ["development", "test", "production"])
def test_TC_API_RF06_03_002_disponible_en_todos_los_entornos(backend_for, env):
    assert_status(soporte.health(backend_for(env)), 200, schemas.HEALTH_200)


@apply("happy_path", "smoke", "riesgo_medio")
def test_TC_API_RF06_03_003_sin_autenticacion(client):
    response = soporte.health(client)
    assert "authorization" not in {k.lower() for k in response.request.headers}
    assert_status(response, 200, schemas.HEALTH_200)


@apply("negativo", "regresion", "riesgo_alto")
def test_TC_API_RF06_03_004_base_de_datos_detenida(client, db_stopped):
    assert assert_status(soporte.health(client), 503, schemas.HEALTH_503) == {
        "status": "error", "database": "disconnected"}
