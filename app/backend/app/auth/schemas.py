"""Datos de entrada y salida de la autenticacion, con las reglas de RF-01."""

import re
from typing import Annotated, Literal

from pydantic import AfterValidator, BaseModel, Field

from app.auth.security import MAX_PASSWORD_BYTES

USERNAME_PATTERN = re.compile(r"[a-z0-9_]{3,30}")

MAX_EMAIL_LENGTH = 254
_ATOM = r"[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+"
_LABEL = r"[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?"
# Solo ASCII, sin puntos dobles ni en los extremos, y con al menos un punto en el dominio.
EMAIL_PATTERN = re.compile(rf"{_ATOM}(?:\.{_ATOM})*@(?:{_LABEL}\.)+{_LABEL}")

MIN_PASSWORD_LENGTH = 8


def normalize_username(value: str) -> str:
    username = value.strip().lower()
    if not USERNAME_PATTERN.fullmatch(username) or not any("a" <= c <= "z" for c in username):
        raise ValueError(
            "Debe tener de 3 a 30 caracteres entre a-z, 0-9 y _, con al menos una letra"
        )
    return username


def normalize_email(value: str) -> str:
    email = value.strip()
    # Se valida antes de pasar a minusculas: lower() convierte algunos caracteres no ASCII en ASCII.
    if len(email) > MAX_EMAIL_LENGTH or not EMAIL_PATTERN.fullmatch(email):
        raise ValueError("Email con formato invalido")
    return email.lower()


def check_new_password(value: str) -> str:
    if len(value) < MIN_PASSWORD_LENGTH:
        raise ValueError(f"Debe tener al menos {MIN_PASSWORD_LENGTH} caracteres")
    # Un caracter UTF-16 suelto (\ud800) no se puede codificar y se rechaza.
    if len(value.encode("utf-8", errors="strict")) > MAX_PASSWORD_BYTES:
        raise ValueError(f"No puede superar los {MAX_PASSWORD_BYTES} bytes")
    return value


Username = Annotated[str, AfterValidator(normalize_username)]
Email = Annotated[str, AfterValidator(normalize_email)]
NewPassword = Annotated[str, AfterValidator(check_new_password)]


class RegisterRequest(BaseModel):
    username: Username
    email: Email
    password: NewPassword


class LoginRequest(BaseModel):
    email: Email
    # Sin los limites del registro: una contrasena fuera de ellos es una credencial incorrecta.
    password: str = Field(min_length=1)


class LoginResponse(BaseModel):
    access_token: str
    token_type: Literal["bearer"] = "bearer"
    username: str


class RegisterResponse(BaseModel):
    id: int
    username: str
    email: str
    access_token: str
    token_type: Literal["bearer"] = "bearer"


class ErrorResponse(BaseModel):
    detail: str
