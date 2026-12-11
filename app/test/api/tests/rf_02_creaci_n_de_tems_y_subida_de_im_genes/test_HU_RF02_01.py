"""HU-RF02-01: registro de items. Casos en casos_de_prueba/.../api/HU-RF02-01.feature."""

import base64
import json
import time
from datetime import datetime
from decimal import Decimal

import jwt
import pytest

import config
from assertions import assert_error, assert_invalid, assert_status
from clients import db, items
from data.images import png
from data.items import BOB, PLACEHOLDER, UNAUTHORIZED, item
from schemas import items as schemas

pytestmark = pytest.mark.api


def apply(*names):
    def decorate(test):
        for name in names:
            test = getattr(pytest.mark, name)(test)
        return test

    return decorate


def created(client, token, **changes) -> tuple:
    """Registra un item valido y devuelve (cuerpo del 201, fila guardada)."""
    body = assert_status(items.create(client, item(**changes), token=token), 201, schemas.ITEM_201)
    rows = [row for row in db.items() if row["id"] == body["id"]]
    assert len(rows) == 1, "el item no esta en la base"
    return body, rows[0]


def assert_rejected(client, token, field: str, **changes) -> None:
    assert_invalid(items.create(client, item(**changes), token=token), field)


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF02_01_001_registro_valido(client, ana, token):
    sent = item(description="Edición limitada", quantity="3", is_public="true")

    body, row = created(client, token, **sent)

    expected = {"name": "Goku SSJ", "category": "Figuras", "description": "Edición limitada",
                "quantity": 3, "is_public": True, "image_url": PLACEHOLDER}
    assert {k: body[k] for k in expected} == expected
    assert {k: row[k] for k in expected} == expected
    assert body["cost_price"] == 45.5 and row["cost_price"] == Decimal("45.50")
    assert row["user_id"] == ana["id"]
    datetime.fromisoformat(body["created_at"].replace("Z", "+00:00"))


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF02_01_002_valores_por_defecto(client, token):
    body, row = created(client, token)

    for values in (body, row):
        assert values["description"] is None
        assert values["is_public"] is False
        assert values["quantity"] == 1
        assert values["image_url"] == PLACEHOLDER


@apply("edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("length, code", [(1, 422), (2, 201), (100, 201), (101, 422)])
def test_TC_API_RF02_01_003_longitud_name(client, token, length, code):
    if code == 201:
        body, row = created(client, token, name="a" * length)
        assert body["name"] == row["name"] == "a" * length
    else:
        assert_rejected(client, token, "name", name="a" * length)
        assert db.items() == []


@apply("negativo", "regresion", "riesgo_medio")
@pytest.mark.parametrize("name", ["", "   ", " a "], ids=["vacio", "espacios", "un_caracter"])
def test_TC_API_RF02_01_004_name_invalido_tras_recortar(client, token, name):
    assert_rejected(client, token, "name", name=name)
    assert db.items() == []


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF02_01_005_name_recortado(client, token):
    body, row = created(client, token, name="  Goku SSJ  ")

    assert body["name"] == row["name"] == "Goku SSJ"


@apply("edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("name", [
    "Ñandú Ü 漫画", "🐉" * 100, "<script>alert(1)</script>", "'; DROP TABLE items;--",
], ids=["unicode", "100_emojis", "xss", "sqli"])
def test_TC_API_RF02_01_006_name_con_cualquier_caracter(client, token, name):
    body, row = created(client, token, name=name)

    assert body["name"] == row["name"] == name


@apply("negativo", "smoke", "riesgo_alto")
@pytest.mark.parametrize("field", ["name", "category", "cost_price"])
def test_TC_API_RF02_01_007_campo_obligatorio_ausente(client, token, field):
    assert_rejected(client, token, field, **{field: None})
    assert db.items() == []


@apply("edge_case", "regresion", "riesgo_alto")
@pytest.mark.parametrize("price, stored", [
    ("0", "0.00"), ("0.00", "0.00"), ("0.01", "0.01"), ("45.5", "45.50"),
    ("99999999.99", "99999999.99"),
])
def test_TC_API_RF02_01_008_cost_price_valido(client, token, price, stored):
    body, row = created(client, token, cost_price=price)

    assert Decimal(str(body["cost_price"])) == row["cost_price"] == Decimal(stored)


@apply("negativo", "regresion", "riesgo_alto")
@pytest.mark.parametrize("price", [
    "100000000", "99999999.991", "99999999.995", "-0.001", "-0.01", "-10", "+5", "10,50", "1e3",
    "NaN", "Infinity", "abc", "", ".", "1.2.3", "1 000",
])
def test_TC_API_RF02_01_009_cost_price_invalido(client, token, price):
    assert_rejected(client, token, "cost_price", cost_price=price)
    assert db.items() == []


@apply("edge_case", "regresion", "riesgo_alto")
@pytest.mark.parametrize("price, stored", [
    ("10.999", "11.00"), ("10.994", "10.99"), ("10.005", "10.01"),
    ("0.005", "0.01"), ("0.004", "0.00"),
])
def test_TC_API_RF02_01_010_redondeo(client, token, price, stored):
    body, row = created(client, token, cost_price=price)

    assert Decimal(str(body["cost_price"])) == row["cost_price"] == Decimal(stored)


@apply("edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("price, stored", [(".5", "0.50"), ("5.", "5.00"), (" 45.50 ", "45.50")])
def test_TC_API_RF02_01_011_formatos_de_cost_price(client, token, price, stored):
    body, row = created(client, token, cost_price=price)

    assert Decimal(str(body["cost_price"])) == row["cost_price"] == Decimal(stored)


@apply("happy_path", "regresion", "riesgo_medio")
@pytest.mark.parametrize("category", schemas.CATEGORIES)
def test_TC_API_RF02_01_012_categorias_permitidas(client, token, category):
    body, row = created(client, token, category=category)

    assert body["category"] == row["category"] == category


@apply("negativo", "regresion", "riesgo_medio")
@pytest.mark.parametrize("category", ["Monedas", "figuras", "Comics", "", " Figuras "],
                         ids=["fuera", "minuscula", "sin_tilde", "vacia", "con_espacios"])
def test_TC_API_RF02_01_013_categoria_invalida(client, token, category):
    assert_rejected(client, token, "category", category=category)
    assert db.items() == []


@apply("edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("length, code", [(500, 201), (501, 422)])
def test_TC_API_RF02_01_014_longitud_description(client, token, length, code):
    if code == 201:
        body, row = created(client, token, description="a" * length)
        assert body["description"] == row["description"] == "a" * length
    else:
        assert_rejected(client, token, "description", description="a" * length)
        assert db.items() == []


@apply("edge_case", "regresion", "riesgo_bajo")
@pytest.mark.parametrize("sent, stored", [
    ("", None), ("   ", None), ("  Edición 2024  ", "Edición 2024"),
], ids=["vacia", "espacios", "recortada"])
def test_TC_API_RF02_01_015_normalizacion_description(client, token, sent, stored):
    body, row = created(client, token, description=sent)

    assert body["description"] == row["description"] == stored


@apply("edge_case", "regresion", "riesgo_bajo")
@pytest.mark.parametrize("newline", ["\r\n", "\n", "\r"], ids=["crlf", "lf", "cr"])
def test_TC_API_RF02_01_016_salto_de_linea(client, token, newline):
    body, row = created(client, token, description="a" * 249 + newline + "a" * 250)

    assert body["description"] == row["description"] == "a" * 249 + "\n" + "a" * 250


@apply("happy_path", "regresion", "riesgo_alto")
@pytest.mark.parametrize("value, stored", [("true", True), ("false", False)])
def test_TC_API_RF02_01_017_is_public_valido(client, token, value, stored):
    body, row = created(client, token, is_public=value)

    assert body["is_public"] is stored and row["is_public"] is stored


@apply("negativo", "regresion", "riesgo_alto")
@pytest.mark.parametrize("value", ["1", "0", "yes", "on", "abc", "TRUE"])
def test_TC_API_RF02_01_018_is_public_invalido(client, token, value):
    assert_rejected(client, token, "is_public", is_public=value)
    assert db.items() == []


@apply("edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("quantity", ["1", "9999"])
def test_TC_API_RF02_01_019_quantity_en_los_limites(client, token, quantity):
    body, row = created(client, token, quantity=quantity)

    assert body["quantity"] == row["quantity"] == int(quantity)


@apply("negativo", "regresion", "riesgo_medio")
@pytest.mark.parametrize("quantity", ["0", "-1", "10000", "1.5", "abc"])
def test_TC_API_RF02_01_020_quantity_invalido(client, token, quantity):
    assert_rejected(client, token, "quantity", quantity=quantity)
    assert db.items() == []


@apply("edge_case", "regresion", "riesgo_bajo")
def test_TC_API_RF02_01_021_quantity_vacio(client, token):
    body, row = created(client, token, quantity="")

    assert body["quantity"] == row["quantity"] == 1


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
def test_TC_API_RF02_01_022_sin_token_valido(client, ana, case):
    value = AUTHORIZATIONS[case](ana)

    response = items.create(client, item(), headers={"Authorization": value} if value else {})

    assert_error(response, 401, UNAUTHORIZED)
    assert db.items() == []


@apply("negativo", "regresion", "riesgo_alto")
def test_TC_API_RF02_01_023_401_prevalece_sobre_422(client, ana):
    response = items.create(client, item(cost_price="-1"))

    assert_error(response, 401, UNAUTHORIZED)
    assert db.items() == []


@apply("negativo", "regresion", "riesgo_alto")
def test_TC_API_RF02_01_024_401_prevalece_sobre_400(client, ana):
    before = db.uploads()

    response = items.create(client, item(), image=("foto.gif", png()))

    assert_error(response, 401, UNAUTHORIZED)
    assert db.items() == [] and db.uploads() == before


@apply("happy_path", "regresion", "riesgo_bajo")
def test_TC_API_RF02_01_025_nombres_duplicados(client, token):
    first, _ = created(client, token)
    second, _ = created(client, token)

    assert first["id"] != second["id"]
    assert [row["name"] for row in db.items()] == ["Goku SSJ", "Goku SSJ"]


@apply("negativo", "regresion", "riesgo_alto")
def test_TC_API_RF02_01_026_no_registrar_a_nombre_de_otro(client, create_user, ana, token):
    bob = create_user(**BOB)

    body, row = created(client, token, user_id=str(bob["id"]))

    assert row["user_id"] == ana["id"]


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF02_01_027_puesta_en_marcha_sobre_base_existente():
    database = "micoleccion_migr_qa_tmp"
    db.create_database(database)
    try:
        # Arrange: esquema de `users` anterior a RF-02, con un usuario y sin `items`.
        db.query(database,
                 "create table users (id serial primary key, username varchar(30) unique not null,"
                 " email varchar(254) unique not null, password_hash varchar(60) not null)")
        db.query(database, "insert into users (username, email, password_hash)"
                           " values ('ana_01', 'ana@example.com', 'x')")

        # Act: arrancar la version con RF-02 y agregar a mano las columnas (app/README.md).
        db.start_app_once(database)
        db.query(database,
                 "alter table users add column is_active boolean not null default true,"
                 " add column show_quantity boolean not null default true")

        # Assert
        assert db.query(database, "select to_regclass('items')") == "items"
        assert db.query(database, "select username, show_quantity, is_active from users") == "ana_01|t|t"
    finally:
        db.drop_database(database)


@apply("edge_case", "regresion", "riesgo_bajo")
def test_TC_API_RF02_01_028_name_con_caracter_nulo(client, token):
    assert_rejected(client, token, "name", name="Go\x00ku")
    assert db.items() == []


@apply("edge_case", "regresion", "riesgo_bajo")
def test_TC_API_RF02_01_029_is_public_vacio(client, token):
    body, row = created(client, token, is_public="")

    assert body["is_public"] is False and row["is_public"] is False


@apply("negativo", "regresion", "riesgo_bajo")
@pytest.mark.parametrize("quantity", [" 3 ", "+3"], ids=["espacios", "signo"])
def test_TC_API_RF02_01_030_quantity_con_espacios_o_signo(client, token, quantity):
    assert_rejected(client, token, "quantity", quantity=quantity)
    assert db.items() == []
