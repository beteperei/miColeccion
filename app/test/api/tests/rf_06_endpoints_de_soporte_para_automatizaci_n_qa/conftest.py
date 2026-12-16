"""Fixtures de RF-06: backends temporales con otro ENV y base de datos detenida."""

import secrets
import socket
import time
import uuid

import httpx
import pytest

import config
from clients import db, soporte
from data.envs import NOT_SET


def _free_port() -> int:
    with socket.socket() as s:
        s.bind(("127.0.0.1", 0))
        return s.getsockname()[1]


@pytest.fixture(scope="session")
def backend_for():
    """Devuelve un cliente HTTP de un backend extra iniciado con ENV=<env> (cache por valor)."""
    if not config.IS_LOCAL:
        pytest.skip("Los backends temporales solo se levantan contra un host local")
    started, clients = {}, []

    def get(env) -> httpx.Client:
        if env in started:
            return started[env]
        name, port = f"qa_rf06_{uuid.uuid4().hex[:8]}", _free_port()
        values, unset = {}, ()
        if env is NOT_SET:
            unset = ("ENV",)
        else:
            values["ENV"] = env
        if env == "production":
            values["JWT_SECRET"] = secrets.token_hex(32)  # production rechaza el secreto por defecto
        clients.append(name)
        db.start_backend(name, port, values, unset)
        client = httpx.Client(base_url=f"http://localhost:{port}", timeout=30)
        for _ in range(60):
            try:
                if soporte.health(client).status_code == 200:
                    break
            except httpx.HTTPError:
                pass
            time.sleep(1)
        else:
            pytest.fail(f"El backend con ENV={env!r} no arranco")
        started[env] = client
        return client

    yield get
    for client in started.values():
        client.close()
    for name in clients:
        db.stop_backend(name)


@pytest.fixture
def db_stopped(client):
    """Detiene la base de datos y la vuelve a iniciar al terminar."""
    db.stop_db()
    yield
    db.start_db()
    for _ in range(60):
        try:
            if soporte.health(client).status_code == 200:
                return
        except httpx.HTTPError:
            pass
        time.sleep(1)
    pytest.exit("La base de datos no volvio a responder tras la prueba", returncode=2)
