"""Peticiones de autenticacion."""

import httpx

REGISTER = "/api/auth/register"
LOGIN = "/api/auth/login"


def register(client: httpx.Client, body: dict) -> httpx.Response:
    return client.post(REGISTER, json=body)


def register_raw(client: httpx.Client, **kwargs) -> httpx.Response:
    """Envia un cuerpo arbitrario (vacio, mal formado o de formulario)."""
    return client.post(REGISTER, **kwargs)


def login(client: httpx.Client, body: dict) -> httpx.Response:
    return client.post(LOGIN, json=body)
