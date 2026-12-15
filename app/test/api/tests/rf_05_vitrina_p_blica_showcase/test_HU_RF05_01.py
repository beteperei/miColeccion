"""HU-RF05-01: vitrina publica por API. Casos en casos_de_prueba/.../api/HU-RF05-01.feature."""

import pytest

from assertions import assert_error, assert_invalid, assert_status
from clients import db, showcase
from schemas import showcase as schemas

pytestmark = pytest.mark.api

NOT_FOUND = schemas.NOT_FOUND


def apply(*names):
    def decorate(test):
        for name in names:
            test = getattr(pytest.mark, name)(test)
        return test

    return decorate


@pytest.fixture(autouse=True)
def background(add):
    """Antecedentes: 3 items publicos (A, B, C) y 2 privados, con cost_price 50.00."""
    public = [add(name) for name in ("Item A", "Item B", "Item C")]
    private = [add(name, public=False) for name in ("P1", "P2")]
    return {"public": public, "private": private}


@pytest.fixture
def ids(background):
    return {"public": [i["id"] for i in background["public"]],
            "private": [i["id"] for i in background["private"]]}


def bulk(add, count: int) -> None:
    for n in range(count):
        add(f"Bulk {n:03d}")


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF05_01_001_consulta_sin_authorization(client, view):
    response = showcase.get(client, "ana_01")
    assert "authorization" not in {k.lower() for k in response.request.headers}
    body = assert_status(response, 200, schemas.SHOWCASE_WITH_QUANTITY_200)
    assert (body["username"], body["total_public_items"]) == ("ana_01", 3)
    assert len(body["items"]) == 3


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF05_01_002_solo_items_publicos(view, ids):
    returned = [i["id"] for i in view()["items"]]
    assert sorted(returned) == sorted(ids["public"])
    assert not set(returned) & set(ids["private"])


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF05_01_003_campos_del_contrato(view):
    body = view()
    assert set(body) == {"username", "total_public_items", "items"}
    for row in body["items"]:
        assert set(row) == {"id", "name", "category", "description", "image_url", "quantity"}
        assert type(row["quantity"]) is int and row["quantity"] == 4


@apply("negativo", "smoke", "riesgo_alto")
@pytest.mark.parametrize("quantity", [True, False])
def test_TC_API_RF05_01_004_cost_price_nunca_se_expone(client, set_quantity, quantity):
    set_quantity(quantity)

    response = showcase.get(client, "ana_01")

    assert response.status_code == 200
    assert "cost_price" not in response.text
    assert "50.00" not in response.text and "50.0" not in response.text
    assert all("cost_price" not in row for row in response.json()["items"])


@apply("negativo", "smoke", "riesgo_medio")
def test_TC_API_RF05_01_005_usuario_inexistente(client):
    assert showcase.get(client, "no_existe").status_code == 404


@apply("negativo", "regresion", "riesgo_alto")
def test_TC_API_RF05_01_006_inactivo_igual_que_inexistente(client, create_user, add):
    other = create_user(username="inactivo_01", email="inactivo@example.com")
    add("Visible", owner=other["access_token"])
    db.deactivate_user("inactivo_01")

    inactive = showcase.get(client, "inactivo_01")
    missing = showcase.get(client, "no_existe")

    assert inactive.status_code == missing.status_code == 404
    assert inactive.json() == missing.json() == NOT_FOUND


@apply("edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("private_only", [False, True], ids=["sin_items", "solo_privados"])
def test_TC_API_RF05_01_007_usuario_sin_items_publicos(client, create_user, add, private_only):
    other = create_user(username="sin_items", email="sin@example.com")["access_token"]
    if private_only:
        add("Secreto", owner=other, public=False)

    body = assert_status(showcase.get(client, "sin_items"), 200,
                         schemas.SHOWCASE_WITH_QUANTITY_200)

    assert body["total_public_items"] == 0 and body["items"] == []


@apply("negativo", "smoke", "riesgo_alto")
def test_TC_API_RF05_01_008_aislamiento_entre_usuarios(view, beto, add):
    vegeta = add("Vegeta", owner=beto)

    body = view()

    assert vegeta["id"] not in [i["id"] for i in body["items"]]
    assert "Vegeta" not in [i["name"] for i in body["items"]]
    assert body["total_public_items"] == 3


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF05_01_009_paginacion(view, add):
    bulk(add, 117)  # 3 de los antecedentes + 117 = 120

    first = view(query="page=1&limit=50")
    second = view(query="page=2&limit=50")
    third = view(query="page=3&limit=50")

    assert len(first["items"]) == len(second["items"]) == 50 and len(third["items"]) == 20
    assert first["total_public_items"] == second["total_public_items"] == 120
    ids_ = [i["id"] for p in (first, second, third) for i in p["items"]]
    assert len(set(ids_)) == 120


@apply("edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("page", ["2", "5", "99999999999"])
def test_TC_API_RF05_01_010_pagina_fuera_de_rango(view, page):
    body = view(query=f"page={page}&limit=50")
    assert body["items"] == [] and body["total_public_items"] == 3


@apply("edge_case", "smoke", "riesgo_medio")
@pytest.mark.parametrize("page, limit, code", [
    ("1", "1", 200), ("1", "100", 200), ("1", "101", 422), ("0", "50", 422),
    ("-1", "50", 422), ("1", "0", 422), ("1", "abc", 422), ("abc", "50", 422),
])
def test_TC_API_RF05_01_011_valores_de_page_y_limit(client, page, limit, code):
    response = showcase.get(client, "ana_01", f"page={page}&limit={limit}")
    if code == 200:
        assert_status(response, 200, schemas.SHOWCASE_WITH_QUANTITY_200)
    else:
        assert_invalid(response, "page" if limit in ("1", "50") else "limit")


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF05_01_012_valores_por_defecto(view, add):
    bulk(add, 117)

    default = view()
    explicit = view(query="page=1&limit=50")

    assert len(default["items"]) == 50
    assert default["items"] == explicit["items"]
    assert "page" not in default and "limit" not in default


@apply("happy_path", "smoke", "riesgo_medio")
def test_TC_API_RF05_01_013_orden_mas_reciente_primero(view, ids):
    assert [i["id"] for i in view()["items"]] == list(reversed(ids["public"]))


@apply("edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("route, code", [
    ("ANA_01", 200), ("%20ana_01%20", 200), ("a%20b", 404), ("x", 404), ("ana-01", 404),
])
def test_TC_API_RF05_01_014_username_en_la_ruta(client, route, code):
    response = showcase.get(client, route)
    if code == 200:
        assert assert_status(response, 200, schemas.SHOWCASE_WITH_QUANTITY_200)["username"] == "ana_01"
    else:
        assert_error(response, 404, NOT_FOUND)


@apply("negativo", "smoke", "riesgo_medio")
def test_TC_API_RF05_01_015_cuerpo_del_404(client):
    assert_error(showcase.get(client, "no_existe"), 404, NOT_FOUND)


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF05_01_016_sin_quantity_si_show_quantity_false(client, set_quantity):
    set_quantity(False)

    body = assert_status(showcase.get(client, "ana_01"), 200, schemas.SHOWCASE_WITHOUT_QUANTITY_200)

    assert len(body["items"]) == 3
    assert all("quantity" not in row for row in body["items"])


@apply("edge_case", "regresion", "riesgo_bajo")
def test_TC_API_RF05_01_017_description_null_se_conserva(view, add):
    add("Sin texto", description=None)

    row = next(i for i in view()["items"] if i["name"] == "Sin texto")

    assert "description" in row and row["description"] is None
