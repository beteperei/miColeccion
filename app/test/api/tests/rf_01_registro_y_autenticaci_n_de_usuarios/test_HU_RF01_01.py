"""HU-RF01-01: registro. Casos en casos_de_prueba/.../api/HU-RF01-01.feature."""

import re
import threading
import time
from concurrent.futures import ThreadPoolExecutor

import jwt
import pytest

import config
from assertions import assert_invalid, assert_status, assert_token
from clients import auth, db
from data.users import ANA, email_of_length, user
from schemas import auth as schemas

pytestmark = pytest.mark.api

USERNAME_TAKEN = "El nombre de usuario ya está registrado"
EMAIL_TAKEN = "El email ya está registrado"


def marks(*names):
    return [getattr(pytest.mark, name) for name in names]


def apply(*names):
    def decorate(test):
        for mark in marks(*names):
            test = mark(test)
        return test

    return decorate


def assert_rejected(client, body: dict, field: str) -> None:
    before = db.users()
    assert_invalid(auth.register(client, body), field)
    assert db.users() == before, "La solicitud rechazada cambio la tabla users"


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF01_01_001_registro_exitoso(client):
    response = auth.register(client, ANA)

    body = assert_status(response, 201, schemas.REGISTER_201)
    assert (body["username"], body["email"]) == (ANA["username"], ANA["email"])
    rows = db.users()
    assert [(r["id"], r["username"], r["email"]) for r in rows] == [
        (body["id"], ANA["username"], ANA["email"])
    ]
    assert ANA["password"] not in response.text
    assert rows[0]["password_hash"] not in response.text


@apply("happy_path", "regresion", "riesgo_alto")
def test_TC_API_RF01_01_002_token_del_registro(client):
    sent_at = time.time()

    body = assert_status(auth.register(client, ANA), 201, schemas.REGISTER_201)

    assert_token(body["access_token"], body["id"], ANA["username"], sent_at)


@apply("happy_path", "regresion", "riesgo_alto")
def test_TC_API_RF01_01_003_password_con_hash_y_sal(create_user):
    create_user()
    create_user(username="beto_01", email="beto@example.com")

    hashes = [row["password_hash"] for row in db.users()]

    assert len(hashes) == 2
    for value in hashes:
        assert re.match(r"^\$(2[aby]|argon2(id|i|d)|scrypt|pbkdf2)[$-]", value), "Hash no reconocido"
        assert ANA["password"] not in value
    assert hashes[0] != hashes[1], "El mismo password produce el mismo valor: sin sal"


@apply("edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("username", [
    "abc", "abcd", "abcdefghijklmnopqrstuvwxyz123", "abcdefghijklmnopqrstuvwxyz1234",
    "ana_01", "a_1", "_a_",
])
def test_TC_API_RF01_01_004_username_valido(client, username):
    response = auth.register(client, user(username=username))

    body = assert_status(response, 201, schemas.REGISTER_201)
    assert body["username"] == username
    assert [row["username"] for row in db.users()] == [username]


@apply("edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("username", ["ab", "abcdefghijklmnopqrstuvwxyz12345", "  ab  "],
                         ids=["2", "31", "2_tras_recortar"])
def test_TC_API_RF01_01_005_username_longitud_invalida(client, username):
    assert_rejected(client, user(username=username), "username")


@apply("negativo", "regresion", "riesgo_medio")
@pytest.mark.parametrize("username", [
    "123", "___", "12_34", "ana perez", "ana-perez", "ana.perez", "peña", "josé", "     ",
])
def test_TC_API_RF01_01_006_username_contenido_no_permitido(client, username):
    assert_rejected(client, user(username=username), "username")


@apply("negativo", "regresion", "riesgo_alto")
@pytest.mark.parametrize("username", [
    "<script>alert(1)</script>", "ana' OR '1'='1", "a'; DROP TABLE users; --", "ana😀",
], ids=["xss", "sqli", "drop", "emoji"])
def test_TC_API_RF01_01_007_username_malicioso(client, create_user, username):
    create_user(username="previo_01", email="previo@example.com")

    assert_rejected(client, user(username=username), "username")


@apply("edge_case", "regresion", "riesgo_alto")
@pytest.mark.parametrize("password", [
    "a" * 8, "a" * 9, "ab cd ef", " " * 8, "ñ" * 8, "😀" * 8, "a" * 71, "a" * 72, "ñ" * 36,
], ids=["8", "9", "con_espacios", "solo_espacios", "8_enie", "8_emojis", "71B", "72B", "36_enie_72B"])
def test_TC_API_RF01_01_008_password_valida(client, password):
    assert_status(auth.register(client, user(password=password)), 201, schemas.REGISTER_201)

    response = auth.login(client, {"email": ANA["email"], "password": password})

    assert_status(response, 200, schemas.LOGIN_200)


@apply("edge_case", "regresion", "riesgo_alto")
@pytest.mark.parametrize("password", ["a" * 7, "ñ" * 7, "😀" * 4, "a" * 73, "ñ" * 37],
                         ids=["7", "7_enie", "4_emojis", "73B", "37_enie_74B"])
def test_TC_API_RF01_01_009_password_fuera_de_limites(client, password):
    assert_rejected(client, user(password=password), "password")


@apply("negativo", "regresion", "riesgo_medio")
@pytest.mark.parametrize("email", [
    "ana", "ana@", "@example.com", "ana example.com", "ana@example", "ana@@example.com",
    "' OR '1'='1",
])
def test_TC_API_RF01_01_010_email_invalido(client, email):
    assert_rejected(client, user(email=email), "email")


@apply("negativo", "regresion", "riesgo_medio")
@pytest.mark.parametrize("condition", ["ausente", "vacio"])
@pytest.mark.parametrize("field", ["username", "email", "password"])
def test_TC_API_RF01_01_011_campo_ausente_o_vacio(client, field, condition):
    body = user(**{field: ""})
    if condition == "ausente":
        del body[field]

    assert_rejected(client, body, field)


@apply("negativo", "regresion", "riesgo_medio")
@pytest.mark.parametrize("field, value", [
    ("username", None), ("username", 12345), ("email", None), ("email", ["a@example.com"]),
    ("password", None), ("password", 12345678),
])
def test_TC_API_RF01_01_012_campo_nulo_o_de_otro_tipo(client, field, value):
    assert_rejected(client, user(**{field: value}), field)


@apply("negativo", "regresion", "riesgo_bajo")
@pytest.mark.parametrize("request_args", [
    {},
    {"content": '{"username":', "headers": {"Content-Type": "application/json"}},
    {"content": "[]", "headers": {"Content-Type": "application/json"}},
    {"data": ANA},
], ids=["sin_cuerpo", "json_mal_formado", "lista", "formulario"])
def test_TC_API_RF01_01_013_cuerpo_no_valido(client, request_args):
    response = auth.register_raw(client, **request_args)

    assert_status(response, 422, schemas.VALIDATION_422)
    assert db.users() == []


@apply("negativo", "regresion", "riesgo_alto")
@pytest.mark.parametrize("username, email, message", [
    ("ana_01", "otra@example.com", USERNAME_TAKEN),
    ("ANA_01", "otra@example.com", USERNAME_TAKEN),
    ("  ana_01  ", "otra@example.com", USERNAME_TAKEN),
    ("otra_01", "ana@example.com", EMAIL_TAKEN),
    ("otra_01", "ANA@Example.com", EMAIL_TAKEN),
    ("otra_01", "  ana@example.com  ", EMAIL_TAKEN),
    ("ana_01", "ana@example.com", USERNAME_TAKEN),
], ids=["username", "username_mayus", "username_espacios", "email", "email_mayus",
        "email_espacios", "ambos"])
def test_TC_API_RF01_01_014_duplicados(client, ana, username, email, message):
    before = db.users()

    response = auth.register(client, user(username=username, email=email))

    assert assert_status(response, 400, schemas.ERROR) == {"detail": message}
    assert db.users() == before


def register_together(client, bodies: list) -> list:
    barrier = threading.Barrier(len(bodies))

    def send(body):
        barrier.wait(timeout=10)
        return auth.register(client, body)

    with ThreadPoolExecutor(max_workers=len(bodies)) as pool:
        return list(pool.map(send, bodies))


def assert_one_winner(responses: list, message: str) -> None:
    statuses = sorted(response.status_code for response in responses)
    assert statuses == [201, 400], [(r.status_code, r.text) for r in responses]
    loser = next(r for r in responses if r.status_code == 400)
    assert loser.json() == {"detail": message}


@apply("negativo", "regresion", "riesgo_alto")
def test_TC_API_RF01_01_015_username_simultaneo(client):
    for n in range(5):
        username = f"ana_0{n}"

        responses = register_together(client, [
            user(username=username, email=f"a_{n}@example.com"),
            user(username=username, email=f"b_{n}@example.com"),
        ])

        assert_one_winner(responses, USERNAME_TAKEN)
        assert [r["username"] for r in db.users()].count(username) == 1


@apply("negativo", "regresion", "riesgo_alto")
def test_TC_API_RF01_01_016_email_simultaneo(client):
    for n in range(5):
        email = f"ana_{n}@example.com"

        responses = register_together(client, [
            user(username=f"a_{n}", email=email),
            user(username=f"b_{n}", email=email),
        ])

        assert_one_winner(responses, EMAIL_TAKEN)
        assert [r["email"] for r in db.users()].count(email) == 1


@apply("happy_path", "regresion", "riesgo_alto")
def test_TC_API_RF01_01_017_username_normalizado(client):
    response = auth.register(client, user(username="  AnA  "))

    body = assert_status(response, 201, schemas.REGISTER_201)
    payload = jwt.decode(body["access_token"], config.JWT_SECRET, algorithms=["HS256"])
    assert body["username"] == payload["username"] == "ana"
    assert [row["username"] for row in db.users()] == ["ana"]


@apply("happy_path", "regresion", "riesgo_alto")
@pytest.mark.parametrize("email", ["Ana@Example.COM", "  ana@example.com  "],
                         ids=["mayusculas", "espacios"])
def test_TC_API_RF01_01_018_email_normalizado(client, email):
    response = auth.register(client, user(email=email))

    body = assert_status(response, 201, schemas.REGISTER_201)
    assert body["email"] == "ana@example.com"
    assert [row["email"] for row in db.users()] == ["ana@example.com"]


@apply("edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("length", [253, 254])
def test_TC_API_RF01_01_019_email_longitud_maxima(client, length):
    email = email_of_length(length)

    response = auth.register(client, user(email=email))

    assert assert_status(response, 201, schemas.REGISTER_201)["email"] == email
    assert [row["email"] for row in db.users()] == [email]


@apply("edge_case", "regresion", "riesgo_medio")
def test_TC_API_RF01_01_020_email_255_caracteres(client):
    assert_rejected(client, user(email=email_of_length(255)), "email")


@apply("negativo", "regresion", "riesgo_medio")
@pytest.mark.parametrize("email", ["ñandú@example.com", "ana@dominió.com", "Kate@example.com"],
                         ids=["local", "dominio", "kelvin"])
def test_TC_API_RF01_01_021_email_no_ascii(client, email):
    assert_rejected(client, user(email=email), "email")


@apply("negativo", "regresion", "riesgo_medio")
def test_TC_API_RF01_01_022_campo_no_especificado(client):
    response = auth.register(client, user(id=999))

    body = assert_status(response, 201, schemas.REGISTER_201)
    assert body["id"] != 999
    assert [row["id"] for row in db.users()] == [body["id"]]


@apply("negativo", "regresion", "riesgo_alto")
@pytest.mark.parametrize("password, body", [
    ("Zq9!x7", user(password="Zq9!x7")),
    ("Secreta-9x7Q", {"username": "ana_01", "password": "Secreta-9x7Q"}),
    ("Secreta-9x7Q", user(email="ana@", password="Secreta-9x7Q")),
    ("Secreta-9x7Q", [user(password="Secreta-9x7Q")]),
], ids=["corta", "campo_ausente", "email_invalido", "lista"])
def test_TC_API_RF01_01_023_422_sin_password(client, password, body):
    response = auth.register(client, body)

    assert_status(response, 422, schemas.VALIDATION_422)
    assert password not in response.text


@apply("edge_case", "regresion", "riesgo_bajo")
def test_TC_API_RF01_01_024_tabuladores_y_saltos_de_linea(client):
    response = auth.register(client, user(username="\tana_01\n", email="\r\n\tana@example.com\t\n"))

    body = assert_status(response, 201, schemas.REGISTER_201)
    assert (body["username"], body["email"]) == ("ana_01", "ana@example.com")
    assert [(r["username"], r["email"]) for r in db.users()] == [("ana_01", "ana@example.com")]


@apply("negativo", "regresion", "riesgo_alto")
@pytest.mark.parametrize("username, email, message", [
    ("ana_01", "otra@example.com", USERNAME_TAKEN),
    ("ANA_01", "otra@example.com", USERNAME_TAKEN),
    ("otra_01", "ana@example.com", EMAIL_TAKEN),
    ("otra_01", "ANA@Example.com", EMAIL_TAKEN),
], ids=["username", "username_mayusculas", "email", "email_mayusculas"])
def test_TC_API_RF01_01_025_datos_de_usuario_inactivo(client, ana, username, email, message):
    db.deactivate_user(ANA["username"])
    before = db.users()
    assert [row["is_active"] for row in before] == [False]

    response = auth.register(client, user(username=username, email=email))

    assert assert_status(response, 400, schemas.ERROR) == {"detail": message}
    assert db.users() == before
