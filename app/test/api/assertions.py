"""Aserciones comunes."""

from datetime import timedelta

import jwt
from jsonschema import validate

import config
from schemas import auth as schemas

BAD_CREDENTIALS = {"detail": "Credenciales incorrectas"}


def assert_status(response, code: int, schema: dict) -> dict:
    assert response.status_code == code, f"{response.status_code}: {response.text}"
    body = response.json()
    validate(body, schema)
    return body


def assert_invalid(response, field: str) -> None:
    body = assert_status(response, 422, schemas.VALIDATION_422)
    fields = [error["loc"][-1] for error in body["detail"]]
    assert field in fields, f"'detail' no indica '{field}': {body}"


def assert_token(token: str, user_id: int, username: str, sent_at: float) -> None:
    assert jwt.get_unverified_header(token)["alg"] == "HS256"
    payload = jwt.decode(token, config.JWT_SECRET, algorithms=["HS256"],
                         options={"require": ["exp"]})
    assert type(payload["user_id"]) is int and payload["user_id"] == user_id
    assert payload["username"] == username
    expected = sent_at + timedelta(hours=24).total_seconds()
    assert abs(payload["exp"] - expected) <= 60, "exp no esta 24 horas despues del envio"


def assert_error(response, code: int, body: dict) -> None:
    assert response.status_code == code, f"{response.status_code}: {response.text}"
    assert response.json() == body
