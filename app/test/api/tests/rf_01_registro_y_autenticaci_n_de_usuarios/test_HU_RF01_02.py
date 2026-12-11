"""HU-RF01-02: inicio de sesion. Casos en casos_de_prueba/.../api/HU-RF01-02.feature."""

import time

import pytest

from assertions import BAD_CREDENTIALS, assert_invalid, assert_status, assert_token
from clients import auth, db
from data.users import ANA, CREDENTIALS
from schemas import auth as schemas

pytestmark = pytest.mark.api


def apply(*names):
    def decorate(test):
        for name in names:
            test = getattr(pytest.mark, name)(test)
        return test

    return decorate


def assert_bad_credentials(response) -> None:
    assert assert_status(response, 401, schemas.ERROR) == BAD_CREDENTIALS


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF01_02_001_login_exitoso(client, ana):
    response = auth.login(client, CREDENTIALS)

    body = assert_status(response, 200, schemas.LOGIN_200)
    assert body["username"] == ANA["username"]


@apply("happy_path", "regresion", "riesgo_alto")
def test_TC_API_RF01_02_002_token_del_login(client, ana):
    sent_at = time.time()

    body = assert_status(auth.login(client, CREDENTIALS), 200, schemas.LOGIN_200)

    assert_token(body["access_token"], ana["id"], ANA["username"], sent_at)


@apply("negativo", "smoke", "riesgo_alto")
@pytest.mark.parametrize("email, password", [
    ("ana@example.com", "Incorrecta"),
    ("ana@example.com", "clave123"),
    ("ana@example.com", "Clave123 "),
    ("nadie@example.com", "Clave123"),
    ("nadie@example.com", "Incorrecta"),
    ("ana@example.com", "' OR '1'='1"),
], ids=["erronea", "mayusculas", "espacio_final", "email_inexistente", "ambos", "sqli"])
def test_TC_API_RF01_02_003_credenciales_incorrectas(client, ana, email, password):
    response = auth.login(client, {"email": email, "password": password})

    assert_bad_credentials(response)


@apply("negativo", "regresion", "riesgo_medio")
@pytest.mark.parametrize("field, body", [
    ("email", {"password": "Clave123"}),
    ("password", {"email": "ana@example.com"}),
    ("email", {"email": "", "password": "Clave123"}),
    ("password", {"email": "ana@example.com", "password": ""}),
    ("email", {"email": "ana@", "password": "Clave123"}),
    ("email", {"email": None, "password": "Clave123"}),
    ("password", {"email": "ana@example.com", "password": None}),
    ("password", {"email": "ana@example.com", "password": 12345678}),
], ids=["email_ausente", "password_ausente", "email_vacio", "password_vacio",
        "email_mal_formado", "email_null", "password_null", "password_numerico"])
def test_TC_API_RF01_02_004_campo_invalido(client, ana, field, body):
    assert_invalid(auth.login(client, body), field)


@apply("happy_path", "regresion", "riesgo_medio")
@pytest.mark.parametrize("email", ["ANA@Example.com", "  ana@example.com  ", "\tana@example.com\n"],
                         ids=["mayusculas", "espacios", "tabulador_y_salto"])
def test_TC_API_RF01_02_005_variantes_del_email(client, ana, email):
    response = auth.login(client, {"email": email, "password": ANA["password"]})

    assert assert_status(response, 200, schemas.LOGIN_200)["username"] == ANA["username"]


@apply("edge_case", "regresion", "riesgo_alto")
@pytest.mark.parametrize("password", ["a", "abcdefg", " " * 8, "a" * 73, "a" * 10000],
                         ids=["1", "7", "solo_espacios", "73B", "10000"])
def test_TC_API_RF01_02_006_password_fuera_de_limites(client, ana, password):
    response = auth.login(client, {"email": ANA["email"], "password": password})

    assert_bad_credentials(response)


@apply("edge_case", "regresion", "riesgo_alto")
def test_TC_API_RF01_02_007_password_no_se_trunca(client, create_user):
    create_user(email="larga@example.com", password="a" * 72)

    response = auth.login(client, {"email": "larga@example.com", "password": "a" * 73})

    assert_bad_credentials(response)
    exact = auth.login(client, {"email": "larga@example.com", "password": "a" * 72})
    assert_status(exact, 200, schemas.LOGIN_200)


@apply("negativo", "regresion", "riesgo_bajo")
@pytest.mark.parametrize("email", ["ñandú@example.com", "ana@dominió.com"],
                         ids=["local", "dominio"])
def test_TC_API_RF01_02_008_email_no_ascii(client, ana, email):
    assert_invalid(auth.login(client, {"email": email, "password": ANA["password"]}), "email")


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF01_02_009_acceso_tras_intentos_fallidos(client, ana):
    wrong = {"email": ANA["email"], "password": "Incorrecta"}
    for _ in range(10):
        assert_bad_credentials(auth.login(client, wrong))

    response = auth.login(client, CREDENTIALS)

    assert_status(response, 200, schemas.LOGIN_200)


@apply("negativo", "regresion", "riesgo_medio")
def test_TC_API_RF01_02_010_password_conserva_espacios(client, create_user):
    create_user(email="espacios@example.com", password="  Clave123  ")

    response = auth.login(client, {"email": "espacios@example.com", "password": "Clave123"})

    assert_bad_credentials(response)
    exact = auth.login(client, {"email": "espacios@example.com", "password": "  Clave123  "})
    assert_status(exact, 200, schemas.LOGIN_200)


@apply("negativo", "regresion", "riesgo_alto")
@pytest.mark.parametrize("body", [
    {"password": "Secreta-9x7Q"},
    {"email": "ana@", "password": "Secreta-9x7Q"},
], ids=["campo_ausente", "email_invalido"])
def test_TC_API_RF01_02_011_422_sin_password(client, ana, body):
    response = auth.login(client, body)

    assert_status(response, 422, schemas.VALIDATION_422)
    assert "Secreta-9x7Q" not in response.text


@apply("negativo", "regresion", "riesgo_alto")
@pytest.mark.parametrize("email, password", [
    ("ana@example.com", "Clave123"),
    ("ANA@Example.com", "Clave123"),
    ("ana@example.com", "Incorrecta"),
], ids=["correctas", "email_mayusculas", "password_erronea"])
def test_TC_API_RF01_02_012_usuario_inactivo(client, ana, email, password):
    assert_status(auth.login(client, CREDENTIALS), 200, schemas.LOGIN_200)
    db.deactivate_user(ANA["username"])

    response = auth.login(client, {"email": email, "password": password})

    assert_bad_credentials(response)
