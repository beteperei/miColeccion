"""Fixtures de RF-03: registro de items como precondicion y consulta del inventario."""

import pytest

from assertions import assert_status
from clients import items
from data.items import item
from schemas import items as schemas

BETO = {"username": "beto_02", "email": "beto@example.com"}


@pytest.fixture
def add(client, token):
    """Registra un item (de "ana_01" salvo otro token) y devuelve el cuerpo del 201."""
    def create(name: str, *, owner: str = None, **fields) -> dict:
        sent = item(**{"name": name, "cost_price": "1.00", **fields})
        response = items.create(client, sent, token=owner or token)
        return assert_status(response, 201, schemas.ITEM_201)

    return create


@pytest.fixture
def numbered(add):
    """"N items numerados": "Item 01" a "Item N", todos de 1.00 y cantidad 1."""
    def create(count: int, **fields) -> list:
        return [add(f"Item {n:02d}", **fields) for n in range(1, count + 1)]

    return create


@pytest.fixture
def inventory(client, token):
    """GET /api/items con 200 y el esquema del requerimiento."""
    def get(owner: str = None, **params) -> dict:
        response = items.list_(client, owner or token, params=params)
        return assert_status(response, 200, schemas.LIST_200)

    return get


@pytest.fixture
def beto(create_user) -> str:
    """Token de "beto_02"."""
    return create_user(**BETO)["access_token"]
