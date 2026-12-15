"""HU-RF04-01: actualizar un item propio. Casos en casos_de_prueba/.../api/HU-RF04-01.feature."""

import pytest

from assertions import assert_error, assert_invalid, assert_status
from clients import db, items
from data import images
from data.items import BAD_FORMAT, PLACEHOLDER, TOO_BIG, UNAUTHORIZED
from data.tokens import AUTHORIZATIONS
from schemas import items as schemas

from clients.estado import row, state

pytestmark = pytest.mark.api

FORBIDDEN = {"detail": "No tienes permiso sobre este ítem"}
NOT_FOUND = {"detail": "Ítem no encontrado"}


def apply(*names):
    def decorate(test):
        for name in names:
            test = getattr(pytest.mark, name)(test)
        return test

    return decorate


def put(client, token, item_id, fields=None, image=None):
    return items.update(client, item_id, fields, image=image, token=token)


def ok(response) -> dict:
    return assert_status(response, 200, schemas.ITEM_201)


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF04_01_001_actualizacion_exitosa(client, token, goku):
    fields = {"name": "Goku SSJ", "category": "Cómics", "description": "Edición 2",
              "cost_price": "60.50", "quantity": "3", "is_public": "true"}

    body = ok(put(client, token, goku["id"], fields))

    assert (body["name"], body["category"], body["description"]) == ("Goku SSJ", "Cómics", "Edición 2")
    assert (body["cost_price"], body["quantity"], body["is_public"]) == (60.5, 3, True)
    assert type(body["cost_price"]) in (int, float) and type(body["quantity"]) is int
    assert (body["id"], body["created_at"]) == (goku["id"], goku["created_at"])
    listed = assert_status(items.list_(client, token), 200, schemas.LIST_200)["items"]
    assert [i for i in listed if i["id"] == goku["id"]] == [body]


@apply("happy_path", "regresion", "riesgo_alto")
def test_TC_API_RF04_01_002_sin_imagen_nueva_se_conserva(client, token, goku):
    uploads = db.uploads()

    body = ok(put(client, token, goku["id"], {"name": "Goku SSJ"}))

    assert body["image_url"] == goku["image_url"]
    assert db.uploads() == uploads


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF04_01_003_imagen_nueva_reemplaza(client, token, goku):
    content = images.png(total=images.MAX_BYTES)

    body = ok(put(client, token, goku["id"], image=("nueva.png", content)))

    assert body["image_url"] != goku["image_url"]
    assert body["image_url"].removeprefix("/static/") in db.uploads()
    stored = items.get_file(client, body["image_url"])
    assert stored.status_code == 200 and stored.content == content


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF04_01_004_imagen_anterior_se_borra(client, token, goku, make_item):
    old = goku["image_url"].removeprefix("/static/")
    assert old in db.uploads()

    ok(put(client, token, goku["id"], image=("nueva.png", images.png())))

    assert old not in db.uploads()


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF04_01_021_placeholder_no_se_borra(client, token, make_item):
    sin_imagen = make_item(with_image=False)
    assert sin_imagen["image_url"] == PLACEHOLDER

    body = ok(put(client, token, sin_imagen["id"], image=("nueva.png", images.png())))

    assert body["image_url"] != PLACEHOLDER
    assert "placeholder.png" in db.uploads()
    assert items.get_file(client, PLACEHOLDER).status_code == 200


REJECTED_IMAGES = {
    "gif": (lambda: ("foto.gif", images.encode("GIF")), 400, BAD_FORMAT),
    "texto_con_extension_png": (lambda: ("foto.png", b"esto no es una imagen"), 400, BAD_FORMAT),
    "png_con_extension_jpg": (lambda: ("foto.jpg", images.png()), 400, BAD_FORMAT),
    "26_millones_de_pixeles": (lambda: ("foto.png", images.png_of_dimensions(5200, 5000)), 400, BAD_FORMAT),
    "5_MB_mas_1_byte": (lambda: ("foto.png", images.png(total=images.MAX_BYTES + 1)), 400, TOO_BIG),
}


@apply("negativo", "regresion", "riesgo_alto")
@pytest.mark.parametrize("case", list(REJECTED_IMAGES))
def test_TC_API_RF04_01_005_imagen_nueva_rechazada(client, token, goku, case):
    make, code, detail = REJECTED_IMAGES[case]
    before = state()

    assert_error(put(client, token, goku["id"], image=make()), code, detail)

    assert state() == before


def long(n):
    return "a" * n


INVALID = {
    "name_1": ("name", "a"), "name_espacios": ("name", "   "), "name_101": ("name", long(101)),
    "category": ("category", "Peluches"), "description_501": ("description", long(501)),
    "cost_negativo": ("cost_price", "-1"), "cost_coma": ("cost_price", "5,50"),
    "cost_3_decimales_excede": ("cost_price", "99999999.991"),
    "qty_10000": ("quantity", "10000"), "qty_negativa": ("quantity", "-1"),
    "qty_decimal": ("quantity", "1.5"), "qty_texto": ("quantity", "abc"),
    "is_public_yes": ("is_public", "yes"),
}


@apply("negativo", "regresion", "riesgo_alto")
@pytest.mark.parametrize("case", list(INVALID))
def test_TC_API_RF04_01_006_campo_invalido(client, token, goku, case):
    field, value = INVALID[case]
    before = state()

    assert_invalid(put(client, token, goku["id"], {field: value}), field)

    assert state() == before


BOUNDARIES = {
    "name_recortado": ("name", "  ab  ", "ab"),
    "qty_1": ("quantity", "1", 1), "qty_9999": ("quantity", "9999", 9999),
    "cost_0": ("cost_price", "0", 0.0), "cost_max": ("cost_price", "99999999.99", 99999999.99),
    "cost_redondeo": ("cost_price", "10.005", 10.01), "cost_punto_inicial": ("cost_price", ".5", 0.5),
    "description_vacia": ("description", "", None),
}


@apply("happy_path", "edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("case", list(BOUNDARIES))
def test_TC_API_RF04_01_007_limites_y_normalizacion(client, token, goku, case):
    field, sent, expected = BOUNDARIES[case]

    body = ok(put(client, token, goku["id"], {field: sent}))

    assert body[field] == expected
    assert items.list_(client, token).json()["items"][0][field] == expected


@apply("negativo", "smoke", "riesgo_alto")
def test_TC_API_RF04_01_008_item_de_otro_usuario(client, token, beto_item):
    before = state()

    assert_error(put(client, token, beto_item["id"], {"name": "Robado"}), 403, FORBIDDEN)

    assert state() == before
    assert row(beto_item["id"])["name"] == "Item de Beto"


@apply("negativo", "regresion", "riesgo_medio")
def test_TC_API_RF04_01_009_item_inexistente(client, token):
    assert_error(put(client, token, 99999, {"name": "Nada"}), 404, NOT_FOUND)


@apply("negativo", "smoke", "riesgo_alto")
@pytest.mark.parametrize("case", list(AUTHORIZATIONS))
def test_TC_API_RF04_01_010_sin_sesion_valida(client, ana, goku, case):
    value = AUTHORIZATIONS[case](ana)
    before = state()

    response = items.update(client, goku["id"], {"name": "Hack"},
                            headers={"Authorization": value} if value else {})

    assert_error(response, 401, UNAUTHORIZED)
    assert state() == before


@apply("happy_path", "regresion", "riesgo_alto")
@pytest.mark.parametrize("is_public", [False, True])
def test_TC_API_RF04_01_011_campos_no_enviados_se_conservan(client, token, make_item, is_public):
    original = make_item(description="Original", is_public=str(is_public).lower())

    body = ok(put(client, token, original["id"], {"name": "Goku SSJ"}))

    assert body == {**original, "name": "Goku SSJ"}
    assert body["is_public"] is is_public


@apply("negativo", "regresion", "riesgo_alto")
def test_TC_API_RF04_01_012_cantidad_cero(client, token, goku):
    before = state()

    assert_invalid(put(client, token, goku["id"], {"quantity": "0"}), "quantity")

    assert state() == before


@apply("negativo", "regresion", "riesgo_alto")
def test_TC_API_RF04_01_013_precedencia_entre_errores(client, token, goku, beto_item):
    gif = ("foto.gif", images.encode("GIF"))

    assert_error(put(client, token, beto_item["id"], {"name": "a"}), 403, FORBIDDEN)
    assert_error(put(client, token, 99999, {"name": "a"}), 404, NOT_FOUND)
    assert_error(put(client, None, 99999, {"name": "a"}), 401, UNAUTHORIZED)
    assert_invalid(put(client, token, goku["id"], {"name": "a"}, image=gif), "name")


@apply("negativo", "regresion", "riesgo_medio")
@pytest.mark.parametrize("item_id", ["abc", "0", "-1", "1.5"])
def test_TC_API_RF04_01_014_identificador_invalido(client, token, item_id):
    assert_status(put(client, token, item_id, {"name": "Nada"}), 422, schemas_validation())


def schemas_validation() -> dict:
    from schemas import auth
    return auth.VALIDATION_422


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF04_01_015_metricas_se_recalculan(client, token, goku, make_item):
    make_item(name="Otro", cost_price="50.00", quantity="1")

    ok(put(client, token, goku["id"], {"cost_price": "60", "quantity": "3"}))

    metrics = assert_status(items.list_(client, token), 200, schemas.LIST_200)["metrics"]
    assert metrics == {"total_items": 4, "total_investment": 230.0}


@apply("happy_path", "regresion", "riesgo_bajo")
def test_TC_API_RF04_01_016_nombre_duplicado_permitido(client, token, goku, make_item):
    make_item(name="Vegeta")

    assert ok(put(client, token, goku["id"], {"name": "Vegeta"}))["name"] == "Vegeta"


@apply("edge_case", "regresion", "riesgo_medio")
def test_TC_API_RF04_01_017_archivo_de_0_bytes_es_no_enviado(client, token, goku):
    uploads = db.uploads()

    body = ok(put(client, token, goku["id"], image=("foto.gif", b"")))

    assert body["image_url"] == goku["image_url"]
    assert db.uploads() == uploads


@apply("edge_case", "regresion", "riesgo_medio")
def test_TC_API_RF04_01_018_solicitud_sin_campos(client, token, goku):
    before = state()

    body = ok(put(client, token, goku["id"]))

    assert body == goku
    assert state() == before


@apply("negativo", "regresion", "riesgo_medio")
def test_TC_API_RF04_01_019_cantidad_vacia(client, token, goku):
    before = state()

    assert_invalid(put(client, token, goku["id"], {"quantity": ""}), "quantity")

    assert state() == before


@apply("edge_case", "regresion", "riesgo_medio")
def test_TC_API_RF04_01_020_descripcion_vacia_la_borra(client, token, make_item):
    original = make_item(description="Edición 2")

    body = ok(put(client, token, original["id"], {"description": ""}))

    assert body["description"] is None
    assert items.list_(client, token).json()["items"][0]["description"] is None
