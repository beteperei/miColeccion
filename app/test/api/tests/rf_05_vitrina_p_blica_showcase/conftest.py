"""Fixtures de RF-05: items de la vitrina y configuracion de show_quantity."""

import pytest

from assertions import assert_status
from clients import items, showcase
from data.items import item
from schemas import items as schemas
from schemas import showcase as showcase_schemas

BETO = {"username": "beto_02", "email": "beto@example.com"}


@pytest.fixture
def add(client, token):
    """Crea un item (de "ana_01" salvo otro token) con POST /api/items y devuelve el cuerpo del 201."""
    def create(name: str = "Goku", *, owner: str = None, public: bool = True, **fields) -> dict:
        sent = item(**{"name": name, "category": "Figuras", "cost_price": "50.00", "quantity": "4",
                       "is_public": "true" if public else "false", **fields})
        return assert_status(items.create(client, sent, token=owner or token), 201, schemas.ITEM_201)

    return create


@pytest.fixture
def beto(create_user) -> str:
    """Token de "beto_02"."""
    return create_user(**BETO)["access_token"]


@pytest.fixture
def set_quantity(client, token):
    """PUT /api/me/showcase-settings como precondicion."""
    def put(value: bool, owner: str = None) -> None:
        response = showcase.put_settings(client, {"show_quantity": value}, token=owner or token)
        assert_status(response, 200, showcase_schemas.SETTINGS_200)

    return put


@pytest.fixture
def view(client):
    """GET /api/showcase/{username} con 200 y el esquema que corresponde a show_quantity."""
    def get(username: str = "ana_01", query: str = None, quantity: bool = True) -> dict:
        schema = (showcase_schemas.SHOWCASE_WITH_QUANTITY_200 if quantity
                  else showcase_schemas.SHOWCASE_WITHOUT_QUANTITY_200)
        return assert_status(showcase.get(client, username, query), 200, schema)

    return get
