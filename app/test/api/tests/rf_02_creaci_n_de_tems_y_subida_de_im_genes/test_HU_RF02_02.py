"""HU-RF02-02: imagen del item. Casos en casos_de_prueba/.../api/HU-RF02-02.feature."""

import re

import pytest

import config
from assertions import assert_error, assert_invalid, assert_status
from clients import db, items
from data import images
from data.items import BAD_FORMAT, PLACEHOLDER, TOO_BIG, item
from schemas import items as schemas

pytestmark = pytest.mark.api

MB = images.MB


def apply(*names):
    def decorate(test):
        for name in names:
            test = getattr(pytest.mark, name)(test)
        return test

    return decorate


def send(client, token, image, **changes):
    return items.create(client, item(**changes), image=image, token=token)


def created(client, token, image, **changes) -> dict:
    return assert_status(send(client, token, image, **changes), 201, schemas.ITEM_201)


def assert_stored(client, body, content: bytes) -> None:
    """La URL es nueva, el archivo esta en /uploads y se entrega byte a byte."""
    assert body["image_url"] != PLACEHOLDER
    assert body["image_url"].removeprefix("/static/") in db.uploads()
    response = items.get_file(client, body["image_url"])
    assert response.status_code == 200
    assert response.content == content, "el archivo guardado difiere del enviado"


@apply("happy_path", "smoke", "riesgo_alto")
@pytest.mark.parametrize("filename, make", [
    ("foto.jpg", images.jpeg), ("foto.jpeg", images.jpeg), ("foto.png", images.png),
    ("foto.webp", images.webp), ("FOTO.JPG", images.jpeg), ("foto.Png", images.png),
], ids=["jpg", "jpeg", "png", "webp", "JPG", "Png"])
def test_TC_API_RF02_02_001_formatos_permitidos(client, token, filename, make):
    content = make(total=MB)

    body = created(client, token, (filename, content))

    assert re.match(schemas.UUID_URL, body["image_url"]), body["image_url"]
    assert body["image_url"].lower().endswith("." + filename.rsplit(".", 1)[1].lower())
    assert_stored(client, body, content)
    assert db.items()[0]["image_url"] == body["image_url"]


@apply("happy_path", "regresion", "riesgo_alto")
def test_TC_API_RF02_02_002_nombres_unicos(client, token):
    first_content, second_content = images.png(color=(1, 2, 3)), images.png(color=(4, 5, 6))

    first = created(client, token, ("foto.png", first_content))
    second = created(client, token, ("foto.png", second_content))

    assert first["image_url"] != second["image_url"]
    assert_stored(client, first, first_content)
    assert_stored(client, second, second_content)


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF02_02_003_sin_imagen(client, token):
    before = db.uploads()

    body = created(client, token, None)

    assert body["image_url"] == PLACEHOLDER and db.uploads() == before
    assert items.get_file(client, PLACEHOLDER).status_code == 200


@apply("negativo", "smoke", "riesgo_alto")
@pytest.mark.parametrize("filename, content", [
    ("foto.gif", images.encode("GIF")),
    ("foto.bmp", images.encode("BMP", size=(16, 16))),
    ("foto.svg", b'<svg xmlns="http://www.w3.org/2000/svg"><script>alert(1)</script></svg>'),
    ("manual.pdf", b"%PDF-1.4\n%%EOF\n"),
    ("foto", images.png()),
], ids=["gif", "bmp", "svg", "pdf", "sin_extension"])
def test_TC_API_RF02_02_004_extension_no_soportada(client, token, unchanged, filename, content):
    assert_error(send(client, token, (filename, content)), 400, BAD_FORMAT)


@apply("edge_case", "regresion", "riesgo_alto")
@pytest.mark.parametrize("size, code", [(5_242_880, 201), (5_242_881, 400), (20 * MB, 400)],
                         ids=["5242880", "5242881", "20MB"])
def test_TC_API_RF02_02_005_peso_maximo(client, token, size, code):
    content, before = images.png(total=size), db.uploads()

    response = send(client, token, ("foto.png", content))

    assert response.status_code == code, f"{response.status_code}: {response.text}"
    if code == 201:
        assert_stored(client, response.json(), content)
    else:
        assert db.items() == [] and db.uploads() == before


@apply("negativo", "regresion", "riesgo_medio")
def test_TC_API_RF02_02_006_mensaje_de_peso_maximo(client, token, unchanged):
    content = images.png(total=5_242_881)

    assert_error(send(client, token, ("foto.png", content)), 400, TOO_BIG)


@apply("negativo", "regresion", "riesgo_alto")
def test_TC_API_RF02_02_007_rechazo_sin_datos_ni_archivos(client, token, unchanged):
    response = send(client, token, ("foto.png", images.png()), cost_price="-1")

    assert_invalid(response, "cost_price")


@apply("edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("filename", ["foto.png", "foto.gif"])
def test_TC_API_RF02_02_008_archivo_vacio(client, token, filename):
    before = db.uploads()

    body = created(client, token, (filename, b""))

    assert body["image_url"] == PLACEHOLDER and db.uploads() == before


@apply("negativo", "regresion", "riesgo_alto")
@pytest.mark.parametrize("filename, content", [
    ("foto.png", b"esto no es una imagen"),
    ("foto.jpg", images.png()),
    ("foto.webp", images.encode("GIF")),
    ("foto.jpeg", b"<!DOCTYPE html><html><script>alert(1)</script></html>"),
    ("foto.png", images.truncated_png()),
], ids=["texto", "png_como_jpg", "gif_como_webp", "html", "png_truncado"])
def test_TC_API_RF02_02_009_contenido_no_corresponde(client, token, unchanged, filename, content):
    assert_error(send(client, token, (filename, content)), 400, BAD_FORMAT)


@apply("negativo", "regresion", "riesgo_medio")
@pytest.mark.parametrize("filename, size", [("foto.gif", None), ("foto.png", 5_242_881)],
                         ids=["formato", "peso"])
def test_TC_API_RF02_02_010_422_prevalece_sobre_400(client, token, unchanged, filename, size):
    response = send(client, token, (filename, images.png(total=size)), cost_price="-1")

    assert_invalid(response, "cost_price")


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF02_02_011_exif_conservado(client, token):
    content = images.jpeg_with_gps()

    body = created(client, token, ("foto.jpg", content))

    assert_stored(client, body, content)


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF02_02_012_imagen_de_item_privado(client, token):
    content = images.png()
    body = created(client, token, ("foto.png", content), is_public="false")

    response = client.get(body["image_url"])  # sin Authorization

    assert response.status_code == 200 and response.content == content


@apply("edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("size, authenticated", [(6 * MB, True), (30 * MB, True), (30 * MB, False)],
                         ids=["6MB", "30MB", "30MB_sin_token"])
def test_TC_API_RF02_02_013_limite_por_nginx(client, token, unchanged, size, authenticated):
    response = items.create(client, item(), image=("foto.png", images.png(total=size)),
                            token=token if authenticated else None,
                            url=f"{config.FRONTEND_URL}/api/items")

    assert_error(response, 400, TOO_BIG)


@apply("edge_case", "regresion", "riesgo_alto")
@pytest.mark.parametrize("width, height, code", [(5000, 5000, 201), (5001, 5000, 400)],
                         ids=["25000000", "25005000"])
def test_TC_API_RF02_02_014_limite_de_dimensiones(client, token, width, height, code):
    content, before = images.png_of_dimensions(width, height), db.uploads()

    response = send(client, token, ("foto.png", content))

    assert response.status_code == code, f"{response.status_code}: {response.text}"
    if code == 201:
        assert_stored(client, response.json(), content)
    else:
        assert db.items() == [] and db.uploads() == before


@apply("negativo", "regresion", "riesgo_medio")
def test_TC_API_RF02_02_015_mensaje_por_dimensiones(client, token, unchanged):
    content = images.png_of_dimensions(5001, 5000)

    assert_error(send(client, token, ("foto.png", content)), 400, BAD_FORMAT)


@apply("negativo", "regresion", "riesgo_bajo")
def test_TC_API_RF02_02_016_extension_y_peso_invalidos(client, token, unchanged):
    response = send(client, token, ("foto.gif", images.png(total=5_242_881)))

    assert response.status_code == 400, f"{response.status_code}: {response.text}"
    assert response.json() in (BAD_FORMAT, TOO_BIG)
