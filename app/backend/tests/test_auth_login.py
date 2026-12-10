"""HU-RF01-02: inicio de sesion."""

import time

import jwt
import pytest

USER = {"username": "ana_01", "email": "ana@example.com", "password": "Clave123"}


@pytest.fixture(autouse=True)
def registered_user(client):
    return client.post("/api/auth/register", json=USER).json()


def login(client, email="ana@example.com", password="Clave123"):
    return client.post("/api/auth/login", json={"email": email, "password": password})


def test_hu_rf01_02_ca01_credenciales_validas(client):
    response = login(client)

    assert response.status_code == 200
    body = response.json()
    assert set(body) == {"access_token", "token_type", "username"}
    assert (body["token_type"], body["username"]) == ("bearer", "ana_01")


def test_hu_rf01_02_ca02_token_hs256_con_24_horas(client, settings, registered_user):
    before = int(time.time())
    token = login(client).json()["access_token"]
    after = int(time.time())

    assert jwt.get_unverified_header(token)["alg"] == "HS256"
    payload = jwt.decode(token, settings.jwt_secret, algorithms=["HS256"])
    assert (payload["user_id"], payload["username"]) == (registered_user["id"], "ana_01")
    assert before + 86400 <= payload["exp"] <= after + 86400


@pytest.mark.parametrize(
    ("email", "password"),
    [
        ("ana@example.com", "Incorrecta"),
        ("ana@example.com", "clave123"),
        ("nadie@example.com", "Clave123"),
    ],
)
def test_hu_rf01_02_ca03_credenciales_incorrectas(client, email, password):
    response = login(client, email, password)

    assert response.status_code == 401
    assert response.json() == {"detail": "Credenciales incorrectas"}


@pytest.mark.parametrize(
    ("body", "field"),
    [
        ({"password": "Clave123"}, "email"),
        ({"email": "ana@example.com"}, "password"),
        ({"email": "", "password": "Clave123"}, "email"),
        ({"email": "ana@example.com", "password": ""}, "password"),
        ({"email": "ana@", "password": "Clave123"}, "email"),
        ({"email": "ñandú@example.com", "password": "Clave123"}, "email"),
        ({"email": "ana@dominió.com", "password": "Clave123"}, "email"),
    ],
)
def test_hu_rf01_02_ca04_ca17_datos_invalidos(client, body, field):
    response = client.post("/api/auth/login", json=body)

    assert response.status_code == 422
    assert [error["loc"][-1] for error in response.json()["detail"]] == [field]
    assert all("input" not in error for error in response.json()["detail"])


@pytest.mark.parametrize(
    "email",
    ["ANA@Example.com", "  ana@example.com  "],
    ids=["ca09-mayusculas", "ca12-espacios"],
)
def test_hu_rf01_02_ca09_ca12_email_normalizado(client, email):
    response = login(client, email)

    assert response.status_code == 200
    assert response.json()["username"] == "ana_01"


@pytest.mark.parametrize("password", ["a", "a" * 7, "a" * 73], ids=["1", "7", "73"])
def test_hu_rf01_02_ca10_password_fuera_de_los_limites(client, password):
    response = login(client, password=password)

    assert response.status_code == 401
    assert response.json() == {"detail": "Credenciales incorrectas"}


def test_hu_rf01_02_ca11_password_de_mas_de_72_bytes_no_se_trunca(client):
    client.post(
        "/api/auth/register",
        json={"username": "larga", "email": "larga@example.com", "password": "a" * 72},
    )

    assert login(client, "larga@example.com", "a" * 72).status_code == 200
    assert login(client, "larga@example.com", "a" * 73).status_code == 401
