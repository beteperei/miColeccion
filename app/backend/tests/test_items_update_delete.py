import io
from datetime import datetime, timedelta, timezone

import jwt
import pytest
from PIL import Image
from sqlalchemy import select, update

from app.models import Item, User


def register(client, username):
    response = client.post(
        "/api/auth/register",
        json={"username": username, "email": f"{username}@example.com", "password": "Clave123"},
    )
    assert response.status_code == 201
    return {"Authorization": f"Bearer {response.json()['access_token']}"}


def png(size=None, dimensions=(4, 4)):
    buffer = io.BytesIO()
    Image.new("RGB", dimensions).save(buffer, "PNG")
    content = buffer.getvalue()
    return content.ljust(size, b"\0") if size else content


def upload(name, content):
    return [("image", (name, content, "application/octet-stream"))]


def create(client, headers, files=None, **extra):
    data = {"name": "Goku", "category": "Figuras", "cost_price": "50.00", "quantity": "2", **extra}
    fields = [(k, (None, v)) for k, v in data.items()] + list(files or [])
    response = client.post("/api/items", headers=headers, files=fields)
    assert response.status_code == 201, response.text
    return response.json()


def put(client, headers, item_id, files=None, **data):
    fields = [(k, (None, v)) for k, v in data.items()] + list(files or [])
    return client.put(f"/api/items/{item_id}", headers=headers, files=fields or None)


def stored(client, item_id):
    with client.app.state.sessions() as session:
        return session.get(Item, item_id)


def uploaded(settings):
    return sorted(p.name for p in settings.uploads_dir.iterdir() if p.name != "placeholder.png")


@pytest.fixture
def auth(client):
    return register(client, "ana_01")


@pytest.fixture
def other(client):
    return register(client, "beto_02")


@pytest.fixture
def item(client, auth):
    return create(client, auth)


def snapshot(client, item_id):
    row = stored(client, item_id)
    return (row.name, row.category, row.description, row.cost_price, row.quantity,
            row.is_public, row.image_url)


# ---------- HU-RF04-01: PUT ----------

def test_hu_rf04_01_ca01_actualizacion_exitosa(client, auth, item):
    response = put(client, auth, item["id"], name="Goku SSJ", category="Cómics",
                   description="Edición 2", cost_price="60.50", quantity="3", is_public="true")

    assert response.status_code == 200
    body = response.json()
    assert set(body) == {"id", "name", "category", "description", "cost_price", "quantity",
                         "is_public", "image_url", "created_at"}
    assert (body["name"], body["category"], body["description"]) == ("Goku SSJ", "Cómics", "Edición 2")
    assert (body["cost_price"], body["quantity"], body["is_public"]) == (60.5, 3, True)
    assert (body["id"], body["created_at"]) == (item["id"], item["created_at"])
    listed = client.get("/api/items", headers=auth).json()["items"]
    assert listed[0]["name"] == "Goku SSJ"


def test_hu_rf04_01_ca02_ca11_ca18_campos_no_enviados_se_conservan(client, auth):
    original = create(client, auth, is_public="true", description="Hola")
    before = snapshot(client, original["id"])

    assert put(client, auth, original["id"]).status_code == 200
    assert snapshot(client, original["id"]) == before

    response = put(client, auth, original["id"], name="Goku SSJ")
    assert response.status_code == 200
    after = snapshot(client, original["id"])
    assert after[0] == "Goku SSJ" and after[1:] == before[1:]
    assert response.json()["is_public"] is True


def test_hu_rf04_01_ca03_ca04_imagen_nueva_reemplaza_y_borra_la_anterior(client, auth, settings):
    original = create(client, auth, files=upload("a.png", png()))
    old = original["image_url"].removeprefix("/static/")
    assert uploaded(settings) == [old]

    response = put(client, auth, original["id"], files=upload("b.png", png(5_242_880)))

    assert response.status_code == 200
    new = response.json()["image_url"]
    assert new != original["image_url"] and new.startswith("/static/") and new.endswith(".png")
    assert uploaded(settings) == [new.removeprefix("/static/")]


def test_hu_rf04_01_ca04_el_placeholder_no_se_borra(client, auth, item, settings):
    assert item["image_url"] == "/static/placeholder.png"

    response = put(client, auth, item["id"], files=upload("b.png", png()))

    assert response.status_code == 200
    assert (settings.uploads_dir / "placeholder.png").exists()


@pytest.mark.parametrize("name,content,detail", [
    ("foto.gif", b"GIF89a" + b"\0" * 20, "Formato de imagen no soportado"),
    ("foto.png", b"texto", "Formato de imagen no soportado"),
    ("foto.jpg", png(), "Formato de imagen no soportado"),
    ("foto.png", png(dimensions=(5000, 5200)), "Formato de imagen no soportado"),
    ("foto.png", png(5_242_881), "La imagen supera el máximo de 5 MB"),
])
def test_hu_rf04_01_ca05_imagen_nueva_rechazada(client, auth, settings, name, content, detail):
    original = create(client, auth, files=upload("a.png", png()))
    before, files = snapshot(client, original["id"]), uploaded(settings)

    response = put(client, auth, original["id"], files=upload(name, content), name="Otro")

    assert response.status_code == 400 and response.json() == {"detail": detail}
    assert snapshot(client, original["id"]) == before and uploaded(settings) == files


@pytest.mark.parametrize("field,value", [
    ("name", "a"), ("name", "   "), ("name", "x" * 101), ("category", "Peluches"),
    ("description", "x" * 501), ("cost_price", "-1"), ("cost_price", "5,50"),
    ("cost_price", "99999999.991"), ("quantity", "10000"), ("quantity", "-1"),
    ("quantity", "1.5"), ("quantity", "abc"), ("is_public", "yes"),
    ("quantity", "0"), ("quantity", ""),
])
def test_hu_rf04_01_ca06_ca12_ca19_campo_invalido(client, auth, item, field, value):
    before = snapshot(client, item["id"])

    response = put(client, auth, item["id"], **{field: value})

    assert response.status_code == 422
    assert isinstance(response.json()["detail"], list)
    assert "input" not in response.text
    assert snapshot(client, item["id"]) == before


@pytest.mark.parametrize("field,sent,attr,expected", [
    ("name", "  ab ", "name", "ab"), ("quantity", "1", "quantity", 1),
    ("quantity", "9999", "quantity", 9999), ("cost_price", "0", "cost_price", 0),
    ("cost_price", "99999999.99", "cost_price", 99999999.99),
    ("cost_price", "10.005", "cost_price", 10.01), ("cost_price", ".5", "cost_price", 0.5),
    ("description", "", "description", None),
])
def test_hu_rf04_01_ca07_ca20_limites_y_normalizacion(client, auth, field, sent, attr, expected):
    original = create(client, auth, description="Edición 2")

    response = put(client, auth, original["id"], **{field: sent})

    assert response.status_code == 200
    assert response.json()[attr] == expected
    saved = getattr(stored(client, original["id"]), attr)
    assert (saved if isinstance(saved, str) or saved is None else float(saved)) == expected


def test_hu_rf04_01_ca08_ca13_item_de_otro_usuario_y_precedencia(client, auth, other, item):
    foreign = create(client, other)
    before = snapshot(client, foreign["id"])

    response = put(client, auth, foreign["id"], name="Robado")
    assert (response.status_code, response.json()) == (
        403, {"detail": "No tienes permiso sobre este ítem"})
    assert snapshot(client, foreign["id"]) == before
    assert put(client, auth, foreign["id"], name="a").status_code == 403
    missing = put(client, auth, 99999, name="a")
    assert (missing.status_code, missing.json()) == (404, {"detail": "Ítem no encontrado"})
    assert put(client, {}, 99999, name="a").status_code == 401
    bad_image = put(client, auth, item["id"], files=upload("foto.gif", b"GIF89a"), name="a")
    assert bad_image.status_code == 422


def test_hu_rf04_01_ca10_sin_sesion(client, item):
    before = snapshot(client, item["id"])

    response = put(client, {}, item["id"], name="x")

    assert (response.status_code, response.json()) == (401, {"detail": "No autenticado"})
    assert snapshot(client, item["id"]) == before


@pytest.mark.parametrize("item_id", ["abc", "0", "-1", "1.5", "99999999999"])
def test_hu_rf04_01_ca14_identificador_invalido(client, auth, item_id):
    assert put(client, auth, item_id, name="Goku").status_code == 422


def test_hu_rf04_01_ca16_nombre_duplicado(client, auth, item):
    create(client, auth, name="Vegeta")
    assert put(client, auth, item["id"], name="Vegeta").status_code == 200


def test_hu_rf04_01_ca17_archivo_vacio_cuenta_como_no_enviado(client, auth, settings):
    original = create(client, auth, files=upload("a.png", png()))

    response = put(client, auth, original["id"], files=upload("foto.gif", b""))

    assert response.status_code == 200
    assert response.json()["image_url"] == original["image_url"]
    assert len(uploaded(settings)) == 1


def test_hu_rf04_01_ca15_las_metricas_se_recalculan(client, auth, item):
    create(client, auth, name="Otro", cost_price="10", quantity="1")
    assert client.get("/api/items", headers=auth).json()["metrics"] == {
        "total_items": 3, "total_investment": 110.0}

    put(client, auth, item["id"], cost_price="60", quantity="3")

    assert client.get("/api/items", headers=auth).json()["metrics"] == {
        "total_items": 4, "total_investment": 190.0}


# ---------- HU-RF04-02: DELETE ----------

def test_hu_rf04_02_ca01_ca02_ca07_eliminacion_y_metricas(client, auth, settings):
    original = create(client, auth, files=upload("a.png", png()))
    create(client, auth, name="Otro", cost_price="10.00", quantity="1")

    response = client.delete(f"/api/items/{original['id']}", headers=auth)

    assert response.status_code == 204 and response.content == b""
    listing = client.get("/api/items", headers=auth).json()
    assert [i["name"] for i in listing["items"]] == ["Otro"]
    assert listing["metrics"] == {"total_items": 1, "total_investment": 10.0}
    assert uploaded(settings) == []


def test_hu_rf04_02_ca07_el_placeholder_no_se_borra(client, auth, item, settings):
    assert client.delete(f"/api/items/{item['id']}", headers=auth).status_code == 204
    assert (settings.uploads_dir / "placeholder.png").exists()


def test_hu_rf04_02_ca03_ca05_inexistente_o_ya_eliminado(client, auth, item):
    client.delete(f"/api/items/{item['id']}", headers=auth)

    for item_id in (item["id"], 99999):
        response = client.delete(f"/api/items/{item_id}", headers=auth)
        assert (response.status_code, response.json()) == (404, {"detail": "Ítem no encontrado"})


def test_hu_rf04_02_ca04_item_de_otro_usuario(client, auth, other):
    foreign = create(client, other)

    response = client.delete(f"/api/items/{foreign['id']}", headers=auth)

    assert (response.status_code, response.json()) == (
        403, {"detail": "No tienes permiso sobre este ítem"})
    assert stored(client, foreign["id"]) is not None


@pytest.mark.parametrize("kind", ["none", "signature", "expired", "inactive"])
def test_hu_rf04_02_ca06_sin_sesion_valida(client, auth, item, settings, kind):
    token = auth["Authorization"].split()[1]
    claims = jwt.decode(token, options={"verify_signature": False})
    headers = {}
    if kind == "signature":
        headers = {"Authorization": "Bearer " + jwt.encode(claims, "otra-clave-de-32-bytes-o-mas-xxxx", "HS256")}
    elif kind == "expired":
        expired = {**claims, "exp": datetime.now(timezone.utc) - timedelta(minutes=1)}
        headers = {"Authorization": "Bearer " + jwt.encode(expired, settings.jwt_secret, "HS256")}
    elif kind == "inactive":
        with client.app.state.sessions() as session:
            session.execute(update(User).values(is_active=False))
            session.commit()
        headers = auth

    response = client.delete(f"/api/items/{item['id']}", headers=headers)

    assert (response.status_code, response.json()) == (401, {"detail": "No autenticado"})
    assert stored(client, item["id"]) is not None


@pytest.mark.parametrize("item_id", ["abc", "0", "-1", "1.5"])
def test_hu_rf04_02_ca08_identificador_invalido(client, auth, item_id):
    assert client.delete(f"/api/items/{item_id}", headers=auth).status_code == 422


def test_hu_rf04_02_ca09_precedencia(client, auth):
    assert client.delete("/api/items/99999").status_code == 401
    assert client.delete("/api/items/99999", headers=auth).status_code == 404
    assert client.delete("/api/items/abc", headers=auth).status_code == 422


def test_hu_rf04_openapi_documenta_put_y_delete(client):
    paths = client.get("/openapi.json").json()["paths"]["/api/items/{item_id}"]
    assert {"put", "delete"} <= set(paths)
    assert set(paths["delete"]["responses"]) >= {"204", "401", "403", "404", "422"}
