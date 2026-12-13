"""HU-RF03-01: listar los items propios. Casos en casos_de_prueba/.../api/HU-RF03-01.feature."""

import base64
import json
import time

import jwt
import pytest

import config
from assertions import assert_error, assert_invalid
from clients import db, items
from data.items import UNAUTHORIZED

pytestmark = pytest.mark.api

FIELDS = ["id", "name", "category", "description", "cost_price", "quantity", "is_public",
          "image_url", "created_at"]


def apply(*names):
    def decorate(test):
        for name in names:
            test = getattr(pytest.mark, name)(test)
        return test

    return decorate


def names(body: dict) -> list:
    return [row["name"] for row in body["items"]]


def numbers(first: int, last: int) -> list:
    return [f"Item {n:02d}" for n in range(first, last + 1)]


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF03_01_001_listado_con_todos_los_campos(add, inventory):
    goku = add("Goku SSJ", description="Edición limitada", cost_price="45.50", quantity="3",
               is_public="true")
    vegeta = add("Vegeta")

    body = inventory()

    assert [{k: row[k] for k in FIELDS} for row in body["items"]] == [goku, vegeta]
    assert (body["total_results"], body["page"], body["limit"]) == (2, 1, 10)


@apply("negativo", "smoke", "riesgo_alto")
def test_TC_API_RF03_01_002_aislamiento_de_datos(add, inventory, beto):
    add("Goku SSJ")
    add("Vegeta")
    add("Naruto", owner=beto, is_public="true")
    add("Luffy", owner=beto)
    add("Zoro", owner=beto)

    mine, theirs = inventory(), inventory(owner=beto)

    assert names(mine) == ["Goku SSJ", "Vegeta"] and mine["total_results"] == 2
    assert names(theirs) == ["Luffy", "Naruto", "Zoro"] and theirs["total_results"] == 3


@apply("negativo", "regresion", "riesgo_alto")
def test_TC_API_RF03_01_003_user_id_ajeno_ignorado(add, inventory, create_user, token):
    other = create_user(username="beto_02", email="beto@example.com")
    add("Goku SSJ")
    add("Naruto", owner=other["access_token"])

    body = inventory(user_id=other["id"])

    assert names(body) == ["Goku SSJ"] and body["total_results"] == 1


@apply("edge_case", "regresion", "riesgo_medio")
def test_TC_API_RF03_01_004_usuario_sin_items(inventory):
    body = inventory()

    assert body["items"] == []
    assert (body["total_results"], body["page"], body["limit"]) == (0, 1, 10)


def _sign(user_id, username, secret=None, expires_in=3600) -> str:
    payload = {"user_id": user_id, "username": username, "exp": int(time.time()) + expires_in}
    return jwt.encode(payload, secret or config.JWT_SECRET, algorithm="HS256")


def _altered(ana) -> str:
    header, payload, signature = ana["access_token"].split(".")
    data = json.loads(base64.urlsafe_b64decode(payload + "=="))
    data["user_id"] += 1
    changed = base64.urlsafe_b64encode(json.dumps(data).encode()).decode().rstrip("=")
    return f"{header}.{changed}.{signature}"


def _inactive(ana) -> str:
    db.deactivate_user(ana["username"])
    return ana["access_token"]


def _unsigned(ana) -> str:
    payload = {"user_id": ana["id"], "username": ana["username"], "exp": int(time.time()) + 3600}
    return jwt.encode(payload, None, algorithm="none")


AUTHORIZATIONS = {
    "sin_cabecera": lambda ana: None,
    "esquema_no_bearer": lambda ana: f"Basic {ana['access_token']}",
    "no_es_jwt": lambda ana: "Bearer no-es-un-jwt",
    "otra_clave": lambda ana: "Bearer " + _sign(ana["id"], ana["username"], secret="x" * 40),
    "alg_none": lambda ana: f"Bearer {_unsigned(ana)}",
    "alterado": lambda ana: f"Bearer {_altered(ana)}",
    "vencido": lambda ana: "Bearer " + _sign(ana["id"], ana["username"], expires_in=-60),
    "usuario_inexistente": lambda ana: "Bearer " + _sign(ana["id"] + 999, ana["username"]),
    "usuario_inactivo": lambda ana: f"Bearer {_inactive(ana)}",
    "username_no_coincide": lambda ana: "Bearer " + _sign(ana["id"], "otro_usuario"),
}


@apply("negativo", "smoke", "riesgo_alto")
@pytest.mark.parametrize("case", list(AUTHORIZATIONS))
def test_TC_API_RF03_01_005_sin_token_valido(client, ana, add, case):
    add("Goku SSJ")
    value = AUTHORIZATIONS[case](ana)

    response = items.list_(client, headers={"Authorization": value} if value else {})

    assert_error(response, 401, UNAUTHORIZED)


@apply("negativo", "regresion", "riesgo_alto")
def test_TC_API_RF03_01_006_401_prevalece_sobre_422(client):
    response = items.list_(client, query="limit=abc&page=0&category=Monedas")

    assert_error(response, 401, UNAUTHORIZED)


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF03_01_007_orden_alfabetico(add, inventory):
    registered = {name: add(name)["id"] for name in
                  ["casa", "Botón", "árbol", "Ñandú", "Oso", "Casa"]}

    body = inventory()

    expected = ["árbol", "Botón", "casa", "Casa", "Ñandú", "Oso"]
    assert names(body) == expected
    assert [row["id"] for row in body["items"]] == [registered[n] for n in expected]


@apply("edge_case", "smoke", "riesgo_medio")
def test_TC_API_RF03_01_008_paginacion_por_defecto(numbered, inventory):
    numbered(12)

    body = inventory()

    assert names(body) == numbers(1, 10)
    assert (body["total_results"], body["page"], body["limit"]) == (12, 1, 10)


@apply("edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("limit", [5, 10, 25, 50])
def test_TC_API_RF03_01_009_tamanos_permitidos(numbered, inventory, limit):
    numbered(60)

    body = inventory(limit=limit)

    assert names(body) == numbers(1, limit)
    assert (body["total_results"], body["limit"]) == (60, limit)


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF03_01_010_segunda_pagina(numbered, inventory):
    numbered(12)

    body = inventory(page=2)

    assert names(body) == numbers(11, 12)
    assert (body["total_results"], body["page"]) == (12, 2)


@apply("edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("page", [3, 1000, 99999999999999999999])
def test_TC_API_RF03_01_011_pagina_fuera_de_rango(numbered, inventory, page):
    numbered(12)

    body = inventory(page=page)

    assert body["items"] == []
    assert (body["total_results"], body["page"]) == (12, page)


@apply("negativo", "regresion", "riesgo_medio")
@pytest.mark.parametrize("query", [
    "limit=0", "limit=4", "limit=6", "limit=9", "limit=11", "limit=20", "limit=24", "limit=26",
    "limit=49", "limit=51", "limit=100", "limit=abc", "page=0", "page=-1", "page=1.5", "page=abc",
])
def test_TC_API_RF03_01_012_paginacion_invalida(client, token, query):
    assert_invalid(items.list_(client, token, query=query), query.split("=")[0])


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF03_01_013_recorrido_de_paginas(add, numbered, inventory):
    copies = [add("Copia")["id"] for _ in range(7)]
    others = [row["id"] for row in numbered(5)]

    pages = [inventory(limit=5, page=page)["items"] for page in (1, 2, 3)]

    assert [len(page) for page in pages] == [5, 5, 2]
    assert [row["id"] for page in pages for row in page] == copies + others


@apply("negativo", "regresion", "riesgo_medio")
@pytest.mark.parametrize("query", ["page=", "limit="])
def test_TC_API_RF03_01_014_paginacion_vacia(client, token, query):
    assert_invalid(items.list_(client, token, query=query), query.split("=")[0])
