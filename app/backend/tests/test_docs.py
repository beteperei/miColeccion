from dataclasses import replace

import pytest
from fastapi.routing import APIRoute
from fastapi.testclient import TestClient

from app.main import create_app


def test_hu_rnf01_02_ca01_swagger_disponible_en_docs(client):
    response = client.get("/docs")

    assert response.status_code == 200
    assert "swagger-ui" in response.text
    assert "/openapi.json" in response.text


def test_hu_rnf01_02_ca02_openapi_incluye_cada_endpoint(client):
    document = client.get("/openapi.json").json()

    assert document["info"]["title"] == "miColeccion API"
    for route in client.app.routes:
        if isinstance(route, APIRoute) and route.include_in_schema:
            for method in route.methods:
                assert method.lower() in document["paths"][route.path]


@pytest.mark.parametrize("path", ["/docs", "/openapi.json"])
def test_hu_rnf01_02_ca03_documentacion_oculta_en_produccion(settings, path):
    production = replace(settings, env="production", jwt_secret="clave-de-prueba-produccion")

    with TestClient(create_app(production)) as client:
        assert client.get(path).status_code == 404
