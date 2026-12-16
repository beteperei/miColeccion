"""Preparacion del entorno: disponibilidad de la API y limpieza de datos."""

import httpx

import config
from clients import db


def check_available(client: httpx.Client) -> None:
    # GET /api/health llega con RF-06; mientras tanto basta con el documento OpenAPI.
    response = client.get("/api/health")
    if response.status_code == 404:
        response = client.get("/openapi.json")
    response.raise_for_status()


def reset(client: httpx.Client) -> None:
    """Usa POST /api/test/reset; si no existe, vacia `users` por SQL con autorizacion explicita."""
    if not config.IS_LOCAL:
        raise RuntimeError(f"No se borran datos en un host no local: {config.BASE_URL}")
    response = client.post("/api/test/reset")
    if response.status_code == 200:
        return
    if response.status_code != 404:
        raise RuntimeError(f"El reset respondio {response.status_code}: {response.text}")
    if not config.ALLOW_DB_TRUNCATE:
        raise RuntimeError(
            "POST /api/test/reset no existe (RF-06). Para vaciar la tabla users por SQL "
            "define ALLOW_DB_TRUNCATE=1."
        )
    db.truncate_users()


# --- Endpoints de soporte (RF-06) ---

def reset_raw(client: httpx.Client) -> httpx.Response:
    return client.post("/api/test/reset")


def seed(client: httpx.Client, query: str = None) -> httpx.Response:
    """POST /api/test/seed. `query` es una cadena ya codificada; None no envia parametros."""
    return client.post("/api/test/seed" + (f"?{query}" if query is not None else ""))


def health(client: httpx.Client) -> httpx.Response:
    return client.get("/api/health")
