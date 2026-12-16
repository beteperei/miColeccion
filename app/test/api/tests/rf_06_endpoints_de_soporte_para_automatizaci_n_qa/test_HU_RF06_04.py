"""HU-RF06-04: restriccion por ENV. Casos en casos_de_prueba/.../api/HU-RF06-04.feature."""

import pytest

from assertions import assert_error
from clients import db, soporte
from data.envs import NOT_SET
from schemas import soporte as schemas

pytestmark = pytest.mark.api

SEED = "username=qa_user&items=1"


def apply(*names):
    def decorate(test):
        for name in names:
            test = getattr(pytest.mark, name)(test)
        return test

    return decorate


def send(http, request: str):
    return soporte.reset_raw(http) if request == "reset" else soporte.seed(http, SEED)


@apply("happy_path", "smoke", "riesgo_alto")
@pytest.mark.parametrize("env", ["development", "test"])
@pytest.mark.parametrize("request_", ["reset", "seed"])
def test_TC_API_RF06_04_001_disponibles_en_entornos_no_productivos(backend_for, env, request_):
    assert send(backend_for(env), request_).status_code != 404


@apply("negativo", "smoke", "riesgo_alto")
@pytest.mark.parametrize("request_", ["reset", "seed"])
def test_TC_API_RF06_04_002_no_disponibles_en_produccion(backend_for, request_):
    assert send(backend_for("production"), request_).status_code == 404


@apply("negativo", "smoke", "riesgo_alto")
def test_TC_API_RF06_04_003_reset_en_produccion_conserva_los_datos(backend_for, client, ana, token):
    from clients import items
    from data.items import item
    for name in ("Goku", "Vegeta"):
        assert items.create(client, item(name=name), token=token).status_code == 201
    users, rows = db.users(), db.items()
    assert len(users) == 1 and len(rows) == 2
    assert soporte.reset_raw(backend_for("production")).status_code == 404
    assert db.users() == users and db.items() == rows


@apply("negativo", "regresion", "riesgo_alto")
def test_TC_API_RF06_04_004_seed_en_produccion_no_crea_datos(backend_for):
    response = soporte.seed(backend_for("production"), "username=qa_user&items=5")
    assert response.status_code == 404
    assert db.users() == [] and db.items() == []


@apply("negativo", "regresion", "riesgo_medio")
def test_TC_API_RF06_04_005_cuerpo_del_404(backend_for):
    assert_error(soporte.reset_raw(backend_for("production")), 404, schemas.NOT_FOUND)


@apply("negativo", "regresion", "riesgo_alto")
@pytest.mark.parametrize("env", ["staging", "Production", ""])
def test_TC_API_RF06_04_006_env_con_otro_valor(backend_for, env):
    assert soporte.reset_raw(backend_for(env)).status_code == 404


@apply("edge_case", "regresion", "riesgo_medio")
def test_TC_API_RF06_04_007_env_sin_definir(backend_for):
    assert soporte.reset_raw(backend_for(NOT_SET)).status_code == 200
