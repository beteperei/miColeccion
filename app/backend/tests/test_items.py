import io
from datetime import datetime, timedelta, timezone

import jwt
import pytest
from PIL import Image
from sqlalchemy import select, text, update

from app.database import build_engine, create_tables
from app.models import Item, User

VALID = {"name": "Goku SSJ", "category": "Figuras", "cost_price": "45.50"}


@pytest.fixture
def user(client):
    response = client.post(
        "/api/auth/register",
        json={"username": "ana_01", "email": "ana@example.com", "password": "Clave123"},
    )
    assert response.status_code == 201
    return response.json()


@pytest.fixture
def auth(user):
    return {"Authorization": f"Bearer {user['access_token']}"}


def create(client, headers, data=None, files=None):
    """Envia siempre multipart/form-data, con o sin archivo."""
    fields = [(k, (None, v)) for k, v in {**VALID, **(data or {})}.items() if v is not None]
    return client.post("/api/items", headers=headers, files=fields + list(files or []))


def stored_items(client):
    with client.app.state.sessions() as session:
        return session.scalars(select(Item).order_by(Item.id)).all()


def uploaded(settings):
    return sorted(p.name for p in settings.uploads_dir.iterdir() if p.name != "placeholder.png")


def test_hu_rf02_01_ca01_registro_con_datos_validos(client, user, auth):
    data = {"description": "Edición limitada", "quantity": "3", "is_public": "true"}

    response = create(client, auth, data)

    assert response.status_code == 201
    body = response.json()
    assert set(body) == {
        "id", "name", "category", "description", "cost_price", "quantity",
        "is_public", "image_url", "created_at",
    }
    assert (body["cost_price"], body["quantity"], body["is_public"]) == (45.5, 3, True)
    [item] = stored_items(client)
    assert (item.user_id, item.name, item.description) == (user["id"], "Goku SSJ", "Edición limitada")


def test_hu_rf02_01_ca02_valores_por_defecto(client, auth):
    body = create(client, auth).json()

    assert body["description"] is None
    assert body["is_public"] is False
    assert body["quantity"] == 1
    assert body["image_url"] == "/static/placeholder.png"


@pytest.mark.parametrize("length,status", [(1, 422), (2, 201), (100, 201), (101, 422)])
def test_hu_rf02_01_ca03_longitud_del_name(client, auth, length, status):
    assert create(client, auth, {"name": "a" * length}).status_code == status


@pytest.mark.parametrize("field", ["name", "category", "cost_price"])
def test_hu_rf02_01_ca04_campo_obligatorio_ausente(client, auth, field):
    response = create(client, auth, {field: None})

    assert response.status_code == 422
    assert [error["loc"][-1] for error in response.json()["detail"]] == [field]
    assert stored_items(client) == []


@pytest.mark.parametrize(
    "price,status",
    [(v, 201) for v in ["0", "0.00", "0.01", "45.5", "99999999.99"]]
    + [
        (v, 422)
        for v in ["100000000", "99999999.991", "-0.001", "-0.01", "-10", "10,50", "1e3",
                  "NaN", "Infinity", "abc", ".", " ", "+1", "١٢"]
    ],
)
def test_hu_rf02_01_ca05_validacion_de_cost_price(client, auth, price, status):
    assert create(client, auth, {"cost_price": price}).status_code == status


@pytest.mark.parametrize("case", ["sin_cabecera", "no_jwt", "otra_clave", "vencido",
                                  "usuario_inexistente", "usuario_inactivo", "otro_username",
                                  "sin_username", "sin_exp"])
def test_hu_rf02_01_ca06_sin_token_valido(client, settings, user, case):
    future = datetime.now(timezone.utc) + timedelta(hours=1)
    past = datetime.now(timezone.utc) - timedelta(seconds=1)
    payload = {"user_id": user["id"], "username": "ana_01", "exp": future}
    tokens = {
        "no_jwt": "abc",
        "otra_clave": jwt.encode(payload, "otra-clave-de-al-menos-32-bytes-000", "HS256"),
        "vencido": jwt.encode({**payload, "exp": past}, settings.jwt_secret, "HS256"),
        "usuario_inexistente": jwt.encode(
            {**payload, "user_id": 999}, settings.jwt_secret, "HS256"
        ),
        "usuario_inactivo": user["access_token"],
        "otro_username": jwt.encode(
            {**payload, "username": "otro_01"}, settings.jwt_secret, "HS256"
        ),
        "sin_username": jwt.encode(
            {"user_id": user["id"], "exp": future}, settings.jwt_secret, "HS256"
        ),
        "sin_exp": jwt.encode(
            {"user_id": user["id"], "username": "ana_01"}, settings.jwt_secret, "HS256"
        ),
    }
    if case == "usuario_inactivo":
        with client.app.state.sessions() as session:
            session.execute(update(User).values(is_active=False))
            session.commit()
    headers = {} if case == "sin_cabecera" else {"Authorization": f"Bearer {tokens[case]}"}

    response = create(client, headers)

    assert response.status_code == 401
    assert response.json() == {"detail": "No autenticado"}
    assert stored_items(client) == []


@pytest.mark.parametrize("sent,saved", [("10.999", 11.00), ("10.994", 10.99), ("10.005", 10.01)])
def test_hu_rf02_01_ca07_redondeo(client, auth, sent, saved):
    assert create(client, auth, {"cost_price": sent}).json()["cost_price"] == saved
    assert float(stored_items(client)[0].cost_price) == saved


@pytest.mark.parametrize("category", ["Figuras", "Cómics", "Cartas", "Videojuegos", "Otros"])
def test_hu_rf02_01_ca08_categorias(client, auth, category):
    response = create(client, auth, {"category": category})

    assert response.status_code == 201
    assert response.json()["category"] == category


@pytest.mark.parametrize("category", ["Monedas", "figuras", "Comics"])
def test_hu_rf02_01_ca09_categoria_fuera_de_la_lista(client, auth, category):
    assert create(client, auth, {"category": category}).status_code == 422
    assert stored_items(client) == []


def test_hu_rf02_01_ca10_espacios_del_name(client, auth):
    assert create(client, auth, {"name": "  Goku SSJ  "}).json()["name"] == "Goku SSJ"
    assert stored_items(client)[0].name == "Goku SSJ"


@pytest.mark.parametrize("name", ["", "   ", " a ", "a\x00b"])
def test_hu_rf02_01_ca11_name_invalido(client, auth, name):
    assert create(client, auth, {"name": name}).status_code == 422


@pytest.mark.parametrize("length,status", [(500, 201), (501, 422)])
def test_hu_rf02_01_ca12_longitud_description(client, auth, length, status):
    assert create(client, auth, {"description": "a" * length}).status_code == status


@pytest.mark.parametrize("sent,saved", [("", None), ("   ", None), ("  Edición 2024  ", "Edición 2024")])
def test_hu_rf02_01_ca13_normalizacion_description(client, auth, sent, saved):
    response = create(client, auth, {"description": sent})

    assert response.status_code == 201
    assert response.json()["description"] == saved


@pytest.mark.parametrize(
    "value,status",
    [("true", 201), ("false", 201)] + [(v, 422) for v in ["1", "0", "yes", "on", "abc", "True"]],
)
def test_hu_rf02_01_ca14_is_public(client, auth, value, status):
    assert create(client, auth, {"is_public": value}).status_code == status


def test_hu_rf02_01_ca15_nombres_repetidos(client, auth):
    first = create(client, auth)
    second = create(client, auth)

    assert (first.status_code, second.status_code) == (201, 201)
    assert first.json()["id"] != second.json()["id"]


def test_hu_rf02_01_ca16_la_autenticacion_prevalece(client):
    assert create(client, {}, {"cost_price": "-1"}).status_code == 401


@pytest.mark.parametrize(
    "quantity,status",
    [("1", 201), ("9999", 201)] + [(v, 422) for v in ["-1", "10000", "1.5", "abc"]],
)
def test_hu_rf02_01_ca17_quantity(client, auth, quantity, status):
    assert create(client, auth, {"quantity": quantity}).status_code == status


def test_hu_rf02_01_ca18_quantity_vacio(client, auth):
    assert create(client, auth, {"quantity": ""}).json()["quantity"] == 1


def test_hu_rf02_01_ca19_quantity_cero(client, auth):
    assert create(client, auth, {"quantity": "0"}).status_code == 422
    assert stored_items(client) == []


@pytest.mark.parametrize("sent,saved", [(".5", 0.5), ("5.", 5.0), (" 45.50 ", 45.5)])
def test_hu_rf02_01_ca20_formatos_de_precio(client, auth, sent, saved):
    assert create(client, auth, {"cost_price": sent}).json()["cost_price"] == saved


def encoded(image_format, **options):
    buffer = io.BytesIO()
    Image.new("RGB", (8, 8), "red").save(buffer, image_format, **options)
    return buffer.getvalue()


def content_for(name):
    extension = name.rsplit(".", 1)[-1].lower()
    return encoded({"png": "PNG", "webp": "WEBP"}.get(extension, "JPEG"))


def image(name, size=None, content=None):
    """Archivo del tipo que indica la extension, rellenado al final hasta `size` bytes."""
    if content is None:
        content = content_for(name)
        if size is not None:
            content = content.ljust(size, b"\0")[:size]
    return [("image", (name, content, "application/octet-stream"))]


@pytest.mark.parametrize("name", ["foto.jpg", "foto.jpeg", "FOTO.JPG", "foto.Png", "foto.webp"])
def test_hu_rf02_02_ca01_guarda_con_nombre_unico(client, auth, settings, name):
    sent = content_for(name)

    url = create(client, auth, files=image(name, content=sent)).json()["image_url"]

    assert url == f"/static/{uploaded(settings)[0]}"
    assert url.rsplit(".", 1)[1] == name.rsplit(".", 1)[1].lower()
    assert client.get(url).content == sent


@pytest.mark.parametrize("name", ["foto.gif", "foto.bmp", "foto.svg", "manual.pdf", "foto"])
def test_hu_rf02_02_ca04_extension_no_soportada(client, auth, settings, name):
    response = create(client, auth, files=image(name, 1024))

    assert response.status_code == 400
    assert response.json() == {"detail": "Formato de imagen no soportado"}
    assert stored_items(client) == [] and uploaded(settings) == []


@pytest.mark.parametrize("size,status", [(5_242_880, 201), (5_242_881, 400)])
def test_hu_rf02_02_ca05_ca09_peso_maximo(client, auth, settings, size, status):
    response = create(client, auth, files=image("foto.png", size))

    assert response.status_code == status
    if status == 400:
        assert response.json() == {"detail": "La imagen supera el máximo de 5 MB"}
        assert uploaded(settings) == []


def test_hu_rf02_02_ca06_ca10_los_campos_prevalecen_y_no_queda_archivo(client, auth, settings):
    response = create(client, auth, {"cost_price": "-1"}, image("foto.gif"))

    assert response.status_code == 422
    assert stored_items(client) == [] and uploaded(settings) == []


@pytest.mark.parametrize("name", ["foto.png", "foto.gif"])
def test_hu_rf02_02_ca07_archivo_de_0_bytes(client, auth, settings, name):
    response = create(client, auth, files=image(name, 0))

    assert response.status_code == 201
    assert response.json()["image_url"] == "/static/placeholder.png"
    assert uploaded(settings) == []


def test_hu_rf02_02_un_fallo_al_guardar_no_deja_archivos(client, auth, settings, monkeypatch):
    def fail(*_):
        raise RuntimeError("sin base de datos")

    monkeypatch.setattr("sqlalchemy.orm.Session.commit", fail)

    with pytest.raises(RuntimeError):
        create(client, auth, files=image("foto.png"))

    assert uploaded(settings) == []


def truncated_png():
    buffer = io.BytesIO()
    Image.effect_noise((64, 64), 50).save(buffer, "PNG")
    return buffer.getvalue()[:200]


@pytest.mark.parametrize(
    "name,content",
    [
        ("foto.png", lambda: b"texto plano"),
        ("foto.jpg", lambda: encoded("PNG")),
        ("foto.webp", lambda: encoded("GIF")),
        ("foto.jpeg", lambda: b"<!DOCTYPE html><html></html>"),
        ("foto.png", truncated_png),
        ("foto.jpg", lambda: encoded("JPEG")[:100]),
        ("foto.png", lambda: encoded("PNG")[:8]),
    ],
)
def test_hu_rf02_02_ca08_contenido_no_valido(client, auth, settings, name, content):
    response = create(client, auth, files=image(name, content=content()))

    assert response.status_code == 400
    assert response.json() == {"detail": "Formato de imagen no soportado"}
    assert stored_items(client) == [] and uploaded(settings) == []


@pytest.mark.parametrize("name", ["foto.jpg", "foto.jpeg"])
def test_hu_rf02_02_un_jpeg_detectado_como_mpo_se_acepta(client, auth, name):
    second = Image.new("RGB", (8, 8), "blue")
    content = encoded("MPO", save_all=True, append_images=[second])
    assert Image.open(io.BytesIO(content)).format == "MPO"

    assert create(client, auth, files=image(name, content=content)).status_code == 201


def test_hu_rf02_02_ca11_conserva_los_metadatos_exif(client, auth, settings):
    exif = Image.Exif()
    exif[0x8825] = {1: "S", 2: (12.0, 2.0, 30.0)}  # GPS
    content = encoded("JPEG", exif=exif.tobytes())

    url = create(client, auth, files=image("foto.jpg", content=content)).json()["image_url"]

    assert (settings.uploads_dir / url.removeprefix("/static/")).read_bytes() == content


def test_hu_rf02_02_ca12_imagen_de_item_privado_sin_token(client, auth):
    url = create(client, auth, {"is_public": "false"}, image("foto.png")).json()["image_url"]

    assert client.get(url).status_code == 200


def test_hu_rf02_01_ca21_columnas_agregadas_a_una_base_con_usuarios(settings):
    engine = build_engine(settings)
    with engine.begin() as connection:
        connection.execute(text(
            "CREATE TABLE users (id serial PRIMARY KEY, username varchar(30) UNIQUE NOT NULL, "
            "email varchar(254) UNIQUE NOT NULL, password_hash varchar(60) NOT NULL)"
        ))
        connection.execute(text(
            "INSERT INTO users (username, email, password_hash) VALUES ('ana_01', 'a@b.co', 'x')"
        ))

    create_tables(engine)
    with engine.begin() as connection:
        connection.execute(text(
            "ALTER TABLE users ADD COLUMN IF NOT EXISTS is_active boolean NOT NULL DEFAULT true, "
            "ADD COLUMN IF NOT EXISTS show_quantity boolean NOT NULL DEFAULT true"
        ))
        row = connection.execute(
            text("SELECT username, show_quantity, is_active FROM users")
        ).one()
        items = connection.execute(text("SELECT count(*) FROM items")).scalar_one()
    engine.dispose()

    assert tuple(row) == ("ana_01", True, True)
    assert items == 0


def test_hu_rf02_01_ca22_un_salto_de_linea_cuenta_como_un_caracter(client, auth):
    response = create(client, auth, {"description": "a" * 249 + "\r\n" + "a" * 250})

    assert response.status_code == 201
    assert response.json()["description"] == "a" * 249 + "\n" + "a" * 250


def deactivate_users(client):
    with client.app.state.sessions() as session:
        session.execute(update(User).values(is_active=False))
        session.commit()


@pytest.mark.parametrize(
    "username,email,detail",
    [
        ("ana_01", "otra@example.com", "El nombre de usuario ya está registrado"),
        ("otra_01", "ana@example.com", "El email ya está registrado"),
    ],
)
def test_hu_rf01_01_ca24_usuario_inactivo_sigue_reservado(client, user, username, email, detail):
    deactivate_users(client)

    response = client.post(
        "/api/auth/register",
        json={"username": username, "email": email, "password": "Clave123"},
    )

    assert response.status_code == 400
    assert response.json() == {"detail": detail}


def test_hu_rf01_02_ca19_usuario_inactivo_no_inicia_sesion(client, user):
    deactivate_users(client)

    response = client.post(
        "/api/auth/login", json={"email": "ana@example.com", "password": "Clave123"}
    )

    assert response.status_code == 401
    assert response.json() == {"detail": "Credenciales incorrectas"}


@pytest.mark.parametrize(
    "size,status", [((5000, 5000), 201), ((5001, 5000), 400), ((15000, 15000), 400)]
)
def test_hu_rf02_02_ca14_ca15_limite_de_pixeles(client, auth, settings, size, status):
    buffer = io.BytesIO()
    Image.new("1", size).save(buffer, "PNG")
    content = buffer.getvalue()
    assert len(content) < 5 * 1024 * 1024

    response = create(client, auth, files=image("foto.png", content=content))

    assert response.status_code == status
    if status == 400:
        assert response.json() == {"detail": "Formato de imagen no soportado"}
        assert stored_items(client) == [] and uploaded(settings) == []
