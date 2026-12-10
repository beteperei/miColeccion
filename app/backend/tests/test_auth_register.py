"""HU-RF01-01: registro."""

import time
from concurrent.futures import ThreadPoolExecutor

import bcrypt
import jwt
import pytest
from sqlalchemy import select

from app.models import User

VALID = {"username": "ana_01", "email": "ana@example.com", "password": "Clave123"}


def register(client, **changes):
    return client.post("/api/auth/register", json={**VALID, **changes})


def stored_users(client):
    with client.app.state.sessions() as session:
        return session.scalars(select(User)).all()


def error_fields(response):
    return [error["loc"][-1] for error in response.json()["detail"]]


def test_hu_rf01_01_ca01_registro_valido(client):
    response = register(client)

    assert response.status_code == 201
    body = response.json()
    assert set(body) == {"id", "username", "email", "access_token", "token_type"}
    assert isinstance(body["id"], int)
    assert (body["username"], body["email"], body["token_type"]) == (
        "ana_01",
        "ana@example.com",
        "bearer",
    )
    assert [(u.username, u.email) for u in stored_users(client)] == [("ana_01", "ana@example.com")]


def test_hu_rf01_01_ca02_token_hs256_con_24_horas(client, settings):
    before = int(time.time())
    body = register(client).json()
    after = int(time.time())

    assert jwt.get_unverified_header(body["access_token"])["alg"] == "HS256"
    payload = jwt.decode(body["access_token"], settings.jwt_secret, algorithms=["HS256"])
    assert payload["user_id"] == body["id"]
    assert payload["username"] == "ana_01"
    assert before + 86400 <= payload["exp"] <= after + 86400


def test_hu_rf01_01_ca03_la_contrasena_se_guarda_con_bcrypt(client):
    register(client)

    stored = stored_users(client)[0].password_hash
    assert stored.startswith("$2b$12$")
    assert bcrypt.checkpw(b"Clave123", stored.encode())


@pytest.mark.parametrize(
    ("username", "code"),
    [
        ("ab", 422),
        ("abc", 201),
        ("abcdefghijklmnopqrstuvwxyz1234", 201),
        ("abcdefghijklmnopqrstuvwxyz12345", 422),
        ("ana_01", 201),
        ("a_1", 201),
        ("123", 422),
        ("___", 422),
        ("12_34", 422),
        ("ana perez", 422),
        ("ana-perez", 422),
        ("ana.perez", 422),
        ("peña", 422),
        ("josé", 422),
    ],
)
def test_hu_rf01_01_ca04_formato_de_username(client, username, code):
    assert register(client, username=username).status_code == code


@pytest.mark.parametrize(
    ("password", "code"),
    [
        ("a" * 7, 422),
        ("a" * 8, 201),
        ("ab cd ef", 201),
        ("a" * 72, 201),
        ("a" * 73, 422),
        ("ñ" * 36, 201),
        ("ñ" * 37, 422),
        ("clave\x00123", 201),
    ],
    ids=["7", "8", "espacios", "72", "73", "72-bytes", "74-bytes", "byte-nulo"],
)
def test_hu_rf01_01_ca05_longitud_de_la_contrasena(client, password, code):
    assert register(client, password=password).status_code == code


def test_hu_rf01_01_ca05_caracter_no_codificable_no_provoca_500(client):
    response = client.post(
        "/api/auth/register",
        content=rb'{"username":"ana_01","email":"ana@example.com","password":"\ud800abcdefgh"}',
        headers={"Content-Type": "application/json"},
    )

    assert response.status_code == 422


@pytest.mark.parametrize(
    "email",
    [
        "ana",
        "ana@",
        "@example.com",
        "ana example.com",
        "ana@example",
        "ana..perez@example.com",
        ".ana@example.com",
        "ana@-example.com",
        "ana@example-.com",
        "ana@@example.com",
    ],
)
def test_hu_rf01_01_ca06_email_invalido(client, email):
    response = register(client, email=email)

    assert response.status_code == 422
    assert error_fields(response) == ["email"]
    assert stored_users(client) == []


@pytest.mark.parametrize("field", ["username", "email", "password"])
@pytest.mark.parametrize("missing", [True, False], ids=["ausente", "vacio"])
def test_hu_rf01_01_ca07_campo_obligatorio(client, field, missing):
    body = dict(VALID)
    if missing:
        del body[field]
    else:
        body[field] = ""

    response = client.post("/api/auth/register", json=body)

    assert response.status_code == 422
    assert error_fields(response) == [field]
    assert stored_users(client) == []


@pytest.mark.parametrize(
    "changes",
    [{"password": "corta"}, {"email": "ana@"}],
    ids=["password-invalida", "otro-campo-invalido"],
)
def test_hu_rf01_01_ca07_el_422_no_devuelve_la_contrasena(client, changes):
    response = register(client, **changes)

    assert response.status_code == 422
    assert all("input" not in error for error in response.json()["detail"])
    assert changes.get("password", VALID["password"]) not in response.text


def test_hu_rf01_01_ca07_el_422_sin_un_campo_no_devuelve_la_contrasena(client):
    response = client.post(
        "/api/auth/register", json={"email": "ana@example.com", "password": "Clave123"}
    )

    assert response.status_code == 422
    assert "Clave123" not in response.text


@pytest.mark.parametrize(
    ("username", "email", "message"),
    [
        ("ana_01", "otra@example.com", "El nombre de usuario ya está registrado"),
        ("ANA_01", "otra@example.com", "El nombre de usuario ya está registrado"),
        ("otra_01", "ana@example.com", "El email ya está registrado"),
        ("otra_01", "ANA@Example.com", "El email ya está registrado"),
        ("ana_01", "ana@example.com", "El nombre de usuario ya está registrado"),
    ],
)
def test_hu_rf01_01_ca08_duplicados(client, username, email, message):
    register(client)

    response = register(client, username=username, email=email)

    assert response.status_code == 400
    assert response.json() == {"detail": message}
    assert len(stored_users(client)) == 1


@pytest.mark.parametrize(
    ("changes", "message"),
    [
        ({"email": "otra@example.com"}, "El nombre de usuario ya está registrado"),
        ({"username": "otra_01"}, "El email ya está registrado"),
    ],
    ids=["mismo-username", "mismo-email"],
)
def test_hu_rf01_01_ca09_registros_simultaneos(client, changes, message):
    with ThreadPoolExecutor(max_workers=2) as pool:
        responses = list(pool.map(lambda body: register(client, **body), [{}, changes]))

    assert sorted(r.status_code for r in responses) == [201, 400]
    assert next(r for r in responses if r.status_code == 400).json() == {"detail": message}
    assert len(stored_users(client)) == 1


def test_hu_rf01_01_ca12_username_normalizado(client, settings):
    body = register(client, username="  AnA  ").json()

    payload = jwt.decode(body["access_token"], settings.jwt_secret, algorithms=["HS256"])
    assert body["username"] == payload["username"] == stored_users(client)[0].username == "ana"


def test_hu_rf01_01_ca13_longitud_tras_quitar_espacios(client):
    assert register(client, username="  ab  ").status_code == 422


@pytest.mark.parametrize(
    "email",
    ["Ana@Example.COM", "  ana@example.com  "],
    ids=["ca14-mayusculas", "ca18-espacios"],
)
def test_hu_rf01_01_ca14_ca18_email_normalizado(client, email):
    response = register(client, email=email)

    assert response.status_code == 201
    assert response.json()["email"] == stored_users(client)[0].email == "ana@example.com"


@pytest.mark.parametrize(("length", "code"), [(254, 201), (255, 422)])
def test_hu_rf01_01_ca15_longitud_maxima_del_email(client, length, code):
    email = "a" * (length - len("@example.com")) + "@example.com"

    assert register(client, email=email).status_code == code


@pytest.mark.parametrize(
    "email", ["ñandú@example.com", "ana@dominió.com", "Kana@example.com"]
)
def test_hu_rf01_01_ca22_email_no_ascii(client, email):
    response = register(client, email=email)

    assert response.status_code == 422
    assert error_fields(response) == ["email"]


def test_hu_rf01_01_las_rutas_de_auth_figuran_en_openapi(client):
    paths = client.get("/openapi.json").json()["paths"]

    assert "post" in paths["/api/auth/register"]
    assert "post" in paths["/api/auth/login"]
