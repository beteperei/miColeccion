"""HU-RF04-02: eliminar un item propio. Casos en casos_de_prueba/.../api/HU-RF04-02.feature."""

import pytest

from assertions import assert_error, assert_status
from clients import db, items
from data.items import PLACEHOLDER, UNAUTHORIZED
from data.tokens import AUTHORIZATIONS
from schemas import auth
from schemas import items as schemas

from clients.estado import state

pytestmark = pytest.mark.api

FORBIDDEN = {"detail": "No tienes permiso sobre este ítem"}
NOT_FOUND = {"detail": "Ítem no encontrado"}


def apply(*names):
    def decorate(test):
        for name in names:
            test = getattr(pytest.mark, name)(test)
        return test

    return decorate


def listing(client, token) -> dict:
    return assert_status(items.list_(client, token), 200, schemas.LIST_200)


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF04_02_001_eliminacion_exitosa(client, token, goku):
    response = items.delete(client, goku["id"], token=token)

    assert response.status_code == 204 and response.content == b""
    assert goku["id"] not in [i["id"] for i in listing(client, token)["items"]]
    assert db.items() == []


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF04_02_002_metricas_se_recalculan(client, token, goku, make_item):
    make_item(name="Otro", cost_price="10.00", quantity="1")

    assert items.delete(client, goku["id"], token=token).status_code == 204

    assert listing(client, token)["metrics"] == {"total_items": 1, "total_investment": 10.0}


@apply("negativo", "regresion", "riesgo_medio")
def test_TC_API_RF04_02_003_eliminar_dos_veces(client, token, goku):
    assert items.delete(client, goku["id"], token=token).status_code == 204

    assert_error(items.delete(client, goku["id"], token=token), 404, NOT_FOUND)


@apply("negativo", "smoke", "riesgo_alto")
def test_TC_API_RF04_02_004_item_de_otro_usuario(client, token, beto_item):
    before = state()

    assert_error(items.delete(client, beto_item["id"], token=token), 403, FORBIDDEN)

    assert state() == before
    assert [r["id"] for r in db.items()] == [beto_item["id"]]


@apply("negativo", "regresion", "riesgo_medio")
def test_TC_API_RF04_02_005_item_inexistente(client, token):
    assert_error(items.delete(client, 99999, token=token), 404, NOT_FOUND)


@apply("negativo", "smoke", "riesgo_alto")
@pytest.mark.parametrize("case", list(AUTHORIZATIONS))
def test_TC_API_RF04_02_006_sin_sesion_valida(client, ana, goku, case):
    value = AUTHORIZATIONS[case](ana)
    before = state()

    response = items.delete(client, goku["id"], headers={"Authorization": value} if value else {})

    assert_error(response, 401, UNAUTHORIZED)
    assert state() == before


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF04_02_007_archivo_de_imagen_eliminado(client, token, goku, make_item):
    old = goku["image_url"].removeprefix("/static/")
    assert old in db.uploads()

    assert items.delete(client, goku["id"], token=token).status_code == 204

    assert old not in db.uploads()


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF04_02_010_placeholder_no_se_borra(client, token, make_item):
    sin_imagen = make_item(with_image=False)
    assert sin_imagen["image_url"] == PLACEHOLDER

    assert items.delete(client, sin_imagen["id"], token=token).status_code == 204

    assert "placeholder.png" in db.uploads()
    assert items.get_file(client, PLACEHOLDER).status_code == 200


@apply("negativo", "regresion", "riesgo_medio")
@pytest.mark.parametrize("item_id", ["abc", "0", "-1", "1.5"])
def test_TC_API_RF04_02_008_identificador_invalido(client, token, item_id):
    assert_status(items.delete(client, item_id, token=token), 422, auth.VALIDATION_422)


@apply("negativo", "regresion", "riesgo_alto")
def test_TC_API_RF04_02_009_precedencia_entre_errores(client, token):
    assert_error(items.delete(client, 99999), 401, UNAUTHORIZED)
    assert_error(items.delete(client, 99999, token=token), 404, NOT_FOUND)
    assert_status(items.delete(client, "abc", token=token), 422, auth.VALIDATION_422)
