"""Peticiones de items y de sus archivos."""

import httpx

ITEMS = "/api/items"


def bearer(token: str) -> dict:
    return {"Authorization": f"Bearer {token}"}


def create(client: httpx.Client, fields: dict, image: tuple = None, token: str = None,
           headers: dict = None, url: str = ITEMS) -> httpx.Response:
    """Envia siempre multipart/form-data. `image` es (nombre, contenido)."""
    parts = [(name, (None, value)) for name, value in fields.items()]
    if image is not None:
        parts.append(("image", image))
    if headers is None:
        headers = bearer(token) if token else {}
    return client.post(url, files=parts, headers=headers, timeout=60)


def list_(client: httpx.Client, token: str = None, params=None, headers: dict = None,
          query: str = None) -> httpx.Response:
    """GET /api/items. `query` es una cadena ya codificada, para enviarla tal cual."""
    if headers is None:
        headers = bearer(token) if token else {}
    url = f"{ITEMS}?{query}" if query is not None else ITEMS
    return client.get(url, params=params, headers=headers)


def get_file(client: httpx.Client, image_url: str) -> httpx.Response:
    return client.get(image_url)


def update(client: httpx.Client, item_id, fields: dict = None, image: tuple = None,
           token: str = None, headers: dict = None) -> httpx.Response:
    """PUT multipart/form-data. Sin campos ni imagen envia un multipart vacio."""
    parts = [(name, (None, value)) for name, value in (fields or {}).items()]
    if image is not None:
        parts.append(("image", image))
    if headers is None:
        headers = bearer(token) if token else {}
    url = f"{ITEMS}/{item_id}"
    if not parts:
        return client.put(url, content=b"--qa--\r\n", timeout=60,
                          headers={**headers, "Content-Type": "multipart/form-data; boundary=qa"})
    return client.put(url, files=parts, headers=headers, timeout=60)


def delete(client: httpx.Client, item_id, token: str = None, headers: dict = None) -> httpx.Response:
    if headers is None:
        headers = bearer(token) if token else {}
    return client.delete(f"{ITEMS}/{item_id}", headers=headers)
