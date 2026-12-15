"""Cabeceras Authorization invalidas, generadas en tiempo de ejecucion."""

import base64
import json
import time

import jwt

import config
from clients import db


def sign(user_id, username, secret=None, expires_in=3600) -> str:
    payload = {"user_id": user_id, "username": username, "exp": int(time.time()) + expires_in}
    return jwt.encode(payload, secret or config.JWT_SECRET, algorithm="HS256")


def altered(ana) -> str:
    header, payload, signature = ana["access_token"].split(".")
    data = json.loads(base64.urlsafe_b64decode(payload + "=="))
    data["user_id"] += 1
    changed = base64.urlsafe_b64encode(json.dumps(data).encode()).decode().rstrip("=")
    return f"{header}.{changed}.{signature}"


def inactive(ana) -> str:
    db.deactivate_user(ana["username"])
    return ana["access_token"]


AUTHORIZATIONS = {
    "sin_cabecera": lambda ana: None,
    "firma_invalida": lambda ana: f"Bearer {altered(ana)}",
    "vencido": lambda ana: "Bearer " + sign(ana["id"], ana["username"], expires_in=-60),
    "usuario_inactivo": lambda ana: f"Bearer {inactive(ana)}",
}
