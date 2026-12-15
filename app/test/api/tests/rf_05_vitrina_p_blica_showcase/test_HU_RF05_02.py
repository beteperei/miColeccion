"""HU-RF05-02: configuracion de show_quantity. Casos en casos_de_prueba/.../api/HU-RF05-02.feature."""

import pytest

from assertions import assert_error, assert_invalid, assert_status
from clients import db, showcase
from data.items import UNAUTHORIZED
from data.tokens import AUTHORIZATIONS
from schemas import showcase as schemas

pytestmark = pytest.mark.api


def apply(*names):
    def decorate(test):
        for name in names:
            test = getattr(pytest.mark, name)(test)
        return test

    return decorate


@pytest.fixture(autouse=True)
def background(add):
    """Antecedentes: "ana_01" tiene un item publico con quantity 4."""
    return add("Goku", quantity="4")


def settings(response, expected: bool) -> None:
    assert assert_status(response, 200, schemas.SETTINGS_200) == {"show_quantity": expected}


@apply("happy_path", "smoke", "riesgo_medio")
def test_TC_API_RF05_02_001_valor_por_defecto(client, token):
    settings(showcase.get_settings(client, token), True)


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF05_02_002_desactivar_la_cantidad(client, token):
    settings(showcase.put_settings(client, {"show_quantity": False}, token=token), False)
    settings(showcase.get_settings(client, token), False)


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF05_02_003_reactivar_la_cantidad(client, token, set_quantity):
    set_quantity(False)
    settings(showcase.put_settings(client, {"show_quantity": True}, token=token), True)
    settings(showcase.get_settings(client, token), True)


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF05_02_004_la_vitrina_oculta_la_cantidad(client, set_quantity):
    set_quantity(False)
    body = assert_status(showcase.get(client, "ana_01"), 200,
                         schemas.SHOWCASE_WITHOUT_QUANTITY_200)
    assert body["items"] and all("quantity" not in row for row in body["items"])


@apply("happy_path", "smoke", "riesgo_medio")
def test_TC_API_RF05_02_005_la_vitrina_muestra_la_cantidad(client, set_quantity):
    set_quantity(False)
    set_quantity(True)
    body = assert_status(showcase.get(client, "ana_01"), 200, schemas.SHOWCASE_WITH_QUANTITY_200)
    assert [row["quantity"] for row in body["items"]] == [4]


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF05_02_006_aplica_a_todos_los_items(client, add, set_quantity):
    add("Vegeta")
    add("Trunks")
    set_quantity(False)
    body = assert_status(showcase.get(client, "ana_01"), 200,
                         schemas.SHOWCASE_WITHOUT_QUANTITY_200)
    assert len(body["items"]) == 3 and all("quantity" not in row for row in body["items"])


@apply("negativo", "smoke", "riesgo_alto")
@pytest.mark.parametrize("method", ["GET", "PUT"])
def test_TC_API_RF05_02_007_sin_token(client, method):
    if method == "GET":
        response = showcase.get_settings(client)
    else:
        response = showcase.put_settings(client, {"show_quantity": False})
    assert_error(response, 401, UNAUTHORIZED)
    assert db.show_quantity("ana_01") is True


@apply("negativo", "regresion", "riesgo_alto")
@pytest.mark.parametrize("method", ["GET", "PUT"])
@pytest.mark.parametrize("case", ["firma_invalida", "vencido", "usuario_inactivo"])
def test_TC_API_RF05_02_008_token_no_valido(client, ana, method, case):
    value = AUTHORIZATIONS[case](ana)
    headers = {"Authorization": value}
    if method == "GET":
        response = showcase.get_settings(client, headers=headers)
    else:
        response = showcase.put_settings(client, {"show_quantity": False}, headers=headers)
    assert_error(response, 401, UNAUTHORIZED)
    assert db.show_quantity("ana_01") is True


@apply("negativo", "smoke", "riesgo_alto")
def test_TC_API_RF05_02_009_cada_usuario_cambia_solo_su_opcion(client, token, beto):
    settings(showcase.put_settings(client, {"show_quantity": False}, token=token), False)
    settings(showcase.get_settings(client, beto), True)


@apply("negativo", "regresion", "riesgo_medio")
@pytest.mark.parametrize("content", [
    '{"show_quantity": "si"}', '{"show_quantity": 2}', '{"show_quantity": null}',
    '{"show_quantity": "true"}', "{}",
])
def test_TC_API_RF05_02_010_valor_invalido(client, token, content):
    assert_invalid(showcase.put_settings(client, token=token, content=content), "show_quantity")
    settings(showcase.get_settings(client, token), True)
