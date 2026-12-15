"""Fixtures de RF-04: items propios y ajenos, y el estado que un rechazo no debe cambiar."""

import pytest

from assertions import assert_status
from clients import db, items
from data import images
from data.items import item
from schemas import items as schemas

BETO = {"username": "beto_02", "email": "beto@example.com"}


@pytest.fixture(autouse=True)
def clean_uploads(clean_db):
    """Al terminar, borra solo los archivos que la prueba agrego a /uploads."""
    before = db.uploads()
    yield
    db.delete_uploads(db.uploads() - before)


@pytest.fixture
def make_item(client, token):
    """Crea un item con POST /api/items (de "ana_01" salvo otro token) y devuelve el cuerpo del 201."""
    def create(owner: str = None, with_image: bool = True, **fields) -> dict:
        sent = item(**{"name": "Goku", "category": "Figuras", "cost_price": "50.00",
                       "quantity": "2", "is_public": "false", **fields})
        image = ("a1.png", images.png(total=2048)) if with_image else None
        return assert_status(items.create(client, sent, image=image, token=owner or token),
                             201, schemas.ITEM_201)

    return create


@pytest.fixture
def goku(make_item) -> dict:
    """El item 7 de los antecedentes: Goku, Figuras, 50.00, cantidad 2, privado, con imagen."""
    return make_item()


@pytest.fixture
def beto(create_user) -> str:
    return create_user(**BETO)["access_token"]


@pytest.fixture
def beto_item(make_item, beto) -> dict:
    return make_item(owner=beto, name="Item de Beto")
