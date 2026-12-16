"""HU-RF06-02: seed por API. Casos en casos_de_prueba/.../api/HU-RF06-02.feature."""

import re
from datetime import datetime

import pytest

from assertions import assert_error, assert_status
from clients import auth, db, showcase, soporte
from data.users import user
from schemas import auth as auth_schemas
from schemas import items as item_schemas
from schemas import showcase as showcase_schemas
from schemas import soporte as schemas

pytestmark = pytest.mark.api

PASSWORD = "TestPassword123!"
CATEGORIES = ["Figuras", "Cómics", "Cartas", "Videojuegos", "Otros"]


def apply(*names):
    def decorate(test):
        for name in names:
            test = getattr(pytest.mark, name)(test)
        return test

    return decorate


def seed(client, username="qa_collector", items=100) -> dict:
    return assert_status(soporte.seed(client, f"username={username}&items={items}"), 201, schemas.SEED_201)


def timestamp(value: str) -> datetime:
    """Python 3.9 solo lee fracciones de 3 o 6 digitos; PostgreSQL omite ceros finales."""
    return datetime.fromisoformat(re.sub(r"\.(\d+)", lambda m: "." + m.group(1).ljust(6, "0"), value))


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF06_02_001_poblado_exitoso(client):
    body = seed(client)
    assert body == {"username": "qa_collector", "email": "qa_collector@example.com",
                    "password": PASSWORD, "items_created": 100}


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF06_02_002_el_usuario_puede_iniciar_sesion(client):
    seed(client)
    body = assert_status(auth.login(client, {"email": "qa_collector@example.com", "password": PASSWORD}),
                         200, auth_schemas.LOGIN_200)
    assert body["username"] == "qa_collector"


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF06_02_003_items_publicos_con_valores_fijos(client):
    seed(client)
    body = assert_status(showcase.get(client, "qa_collector", "limit=100"), 200,
                         showcase_schemas.SHOWCASE_WITH_QUANTITY_200)
    assert body["total_public_items"] == 100 and len(body["items"]) == 100
    assert all(row["quantity"] == 1 and row["image_url"] == "/static/placeholder.png" for row in body["items"])


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF06_02_004_cantidad_de_items_en_la_base(client):
    seed(client)
    rows, users = db.items(), db.users()
    assert len(rows) == 100
    assert {r["user_id"] for r in rows} == {users[0]["id"]} and all(r["is_public"] is True for r in rows)


@apply("edge_case", "smoke", "riesgo_alto")
@pytest.mark.parametrize("items,code", [("0", 201), ("1", 201), ("10000", 201), ("10001", 422),
                                        ("-1", 422), ("1.5", 422), ("abc", 422)])
def test_TC_API_RF06_02_005_valores_de_items(client, items, code):
    response = soporte.seed(client, f"username=qa_collector&items={items}")
    assert response.status_code == code, f"{response.status_code}: {response.text[:200]}"
    if code == 201:
        assert assert_status(response, 201, schemas.SEED_201)["items_created"] == int(items)
        assert len(db.items()) == int(items)
    else:
        assert_status(response, 422, schemas.VALIDATION_422)
        assert db.users() == [] and db.items() == []


@apply("happy_path", "smoke", "riesgo_medio")
def test_TC_API_RF06_02_006_valores_por_defecto(client):
    body = assert_status(soporte.seed(client), 201, schemas.SEED_201)
    assert body["username"] == "qa_collector" and body["items_created"] == 100
    assert len(db.items()) == 100


@apply("edge_case", "regresion", "riesgo_alto")
@pytest.mark.parametrize("username,code,saved", [
    ("ab", 422, None),
    ("abc", 201, "abc"),
    ("a" * 30, 201, "a" * 30),
    ("a" * 31, 422, None),
    ("Ana_01", 201, "ana_01"),
    ("%20ana_01%20", 201, "ana_01"),
    ("ana-01", 422, None),
    ("123", 422, None),
])
def test_TC_API_RF06_02_007_formato_de_username(client, username, code, saved):
    response = soporte.seed(client, f"username={username}&items=1")
    assert response.status_code == code, f"{response.status_code}: {response.text[:200]}"
    if saved:
        body = assert_status(response, 201, schemas.SEED_201)
        assert body["username"] == saved and body["email"] == f"{saved}@example.com"
        assert [u["username"] for u in db.users()] == [saved]
    else:
        assert_status(response, 422, schemas.VALIDATION_422)
        assert db.users() == []


@apply("negativo", "smoke", "riesgo_alto")
def test_TC_API_RF06_02_008_username_ya_registrado(client):
    seed(client, items=5)
    before = db.items()
    assert_error(soporte.seed(client, "username=qa_collector&items=10"), 400, schemas.DUPLICATE)
    assert db.items() == before and len(db.users()) == 1


@apply("negativo", "regresion", "riesgo_medio")
def test_TC_API_RF06_02_009_username_con_otra_capitalizacion(client):
    seed(client, items=1)
    assert_error(soporte.seed(client, "username=QA_Collector&items=10"), 400, schemas.DUPLICATE)
    assert len(db.users()) == 1 and len(db.items()) == 1


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF06_02_010_datos_de_los_items(client):
    seed(client, items=6)
    rows = db.items()
    assert [r["name"] for r in rows] == [f"Item {n}" for n in range(1, 7)]
    assert [r["category"] for r in rows] == CATEGORIES + ["Figuras"]
    assert all(str(r["cost_price"]) == "10.00" and r["description"] is None and r["quantity"] == 1
               for r in rows)
    created = [timestamp(r["created_at"]) for r in rows]
    assert all(later > earlier for earlier, later in zip(created, created[1:])), created


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF06_02_011_estado_del_usuario(client):
    seed(client, items=1)
    (row,) = db.users()
    assert row["is_active"] is True and row["show_quantity"] is True


@apply("edge_case", "regresion", "riesgo_bajo")
def test_TC_API_RF06_02_012_seed_sin_items(client):
    assert seed(client, items=0)["items_created"] == 0
    assert [u["username"] for u in db.users()] == ["qa_collector"] and db.items() == []


@apply("happy_path", "regresion", "riesgo_bajo")
def test_TC_API_RF06_02_013_sin_autenticacion(client):
    response = soporte.seed(client, "username=qa_collector&items=1")
    assert "authorization" not in {k.lower() for k in response.request.headers}
    assert_status(response, 201, schemas.SEED_201)


@apply("happy_path", "regresion", "riesgo_alto")
def test_TC_API_RF06_02_014_no_limpia_datos_previos(client, ana, token):
    from clients import items as items_client
    from data.items import item
    for name in ("Goku", "Vegeta"):
        assert_status(items_client.create(client, item(name=name), token=token), 201, item_schemas.ITEM_201)
    seed(client, items=3)
    rows = db.items()
    assert len(rows) == 5 and len([r for r in rows if r["user_id"] == 1]) == 2
    assert {u["username"] for u in db.users()} == {"ana_01", "qa_collector"}
