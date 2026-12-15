"""Peticiones de la vitrina publica y de su configuracion."""

import httpx

SHOWCASE = "/api/showcase"
SETTINGS = "/api/me/showcase-settings"


def get(client: httpx.Client, username: str, query: str = None) -> httpx.Response:
    """GET /api/showcase/{username} sin Authorization. `query` es una cadena ya codificada."""
    url = f"{SHOWCASE}/{username}" + (f"?{query}" if query is not None else "")
    return client.get(url)


def get_settings(client: httpx.Client, token: str = None, headers: dict = None) -> httpx.Response:
    if headers is None:
        headers = {"Authorization": f"Bearer {token}"} if token else {}
    return client.get(SETTINGS, headers=headers)


def put_settings(client: httpx.Client, body=None, token: str = None, headers: dict = None,
                 content: str = None) -> httpx.Response:
    """PUT JSON. `content` envia un cuerpo JSON ya serializado (por ejemplo `{}`)."""
    if headers is None:
        headers = {"Authorization": f"Bearer {token}"} if token else {}
    if content is not None:
        return client.put(SETTINGS, content=content, headers={**headers, "Content-Type": "application/json"})
    return client.put(SETTINGS, json=body, headers=headers)
