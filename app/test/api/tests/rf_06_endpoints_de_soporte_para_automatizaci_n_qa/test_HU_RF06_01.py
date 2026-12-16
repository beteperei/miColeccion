"""HU-RF06-01: reset por API. Casos en casos_de_prueba/.../api/HU-RF06-01.feature."""

import pytest

from assertions import assert_error, assert_status
from clients import auth, db, items, soporte
from data.images import png
from data.items import UNAUTHORIZED, item
from data.users import user
from schemas import auth as auth_schemas
from schemas import items as item_schemas
from schemas import soporte as schemas

pytestmark = pytest.mark.api


def apply(*names):
    def decorate(test):
        for name in names:
            test = getattr(pytest.mark, name)(test)
        return test

    return decorate


def reset(client) -> None:
    assert_status(soporte.reset_raw(client), 200, schemas.RESET_200)


def create_item(client, token, name="Goku", image=None) -> dict:
    sent = item(name=name, category="Figuras", cost_price="50.00")
    return assert_status(items.create(client, sent, image=image, token=token), 201, item_schemas.ITEM_201)


@pytest.fixture
def populated(client, create_user):
    """2 usuarios y 5 items."""
    ana = create_user()["access_token"]
    beto = create_user(username="beto_02", email="beto@example.com")["access_token"]
    for n in range(3):
        create_item(client, ana, f"Ana {n}")
    for n in range(2):
        create_item(client, beto, f"Beto {n}")
    assert len(db.users()) == 2 and len(db.items()) == 5
    return ana


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF06_01_001_reinicio_exitoso(client, populated):
    assert assert_status(soporte.reset_raw(client), 200, schemas.RESET_200) == {"status": "reset_complete"}


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF06_01_002_se_vacian_users_e_items(client, populated):
    reset(client)
    assert db.users() == [] and db.items() == []


@apply("happy_path", "regresion", "riesgo_alto")
@pytest.mark.parametrize("estado", ["activa", "desactivada"])
def test_TC_API_RF06_01_003_borrado_fisico_de_usuarios(client, ana, estado):
    if estado == "desactivada":
        db.deactivate_user("ana_01")
        assert [u["is_active"] for u in db.users()] == [False]
    reset(client)
    assert [u for u in db.users() if u["username"] == "ana_01"] == []


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF06_01_004_reinicio_de_secuencias(client, populated):
    reset(client)
    registered = assert_status(auth.register(client, user()), 201, auth_schemas.REGISTER_201)
    created = create_item(client, registered["access_token"])
    assert registered["id"] == 1 and created["id"] == 1


@apply("happy_path", "regresion", "riesgo_alto")
def test_TC_API_RF06_01_005_limpieza_de_uploads(client, token):
    names = []
    for n in range(3):
        body = create_item(client, token, f"Con imagen {n}", image=("foto.png", png(color=(n, 50, 90)), "image/png"))
        names.append(body["image_url"])
    assert "placeholder.png" in db.uploads() and len(db.uploads()) == 4
    reset(client)
    assert db.uploads() == {"placeholder.png"}
    assert items.get_file(client, "/static/placeholder.png").status_code == 200
    assert [items.get_file(client, url).status_code for url in names] == [404, 404, 404]


@apply("happy_path", "regresion", "riesgo_alto")
def test_TC_API_RF06_01_006_tokens_previos_invalidos(client, token):
    reset(client)
    response = items.create(client, item(category="Figuras"), token=token)
    assert_error(response, 401, UNAUTHORIZED)


@apply("edge_case", "regresion", "riesgo_bajo")
def test_TC_API_RF06_01_007_reinicio_idempotente(client):
    reset(client)
    assert db.users() == [] and db.items() == [] and db.uploads() == {"placeholder.png"}
    reset(client)
    assert db.users() == [] and db.uploads() == {"placeholder.png"}


@apply("happy_path", "smoke", "riesgo_medio")
def test_TC_API_RF06_01_008_sin_autenticacion(client):
    response = soporte.reset_raw(client)
    assert "authorization" not in {k.lower() for k in response.request.headers}
    assert assert_status(response, 200, schemas.RESET_200) == {"status": "reset_complete"}
