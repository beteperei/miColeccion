import pytest
from sqlalchemy import update

from app.models import User

from tests.test_items_list import create, register


def showcase(client, path="ana_01", query=""):
    return client.get(f"/api/showcase/{path}{query}")


@pytest.fixture
def auth(client):
    return register(client, "ana_01")


def deactivate(client, username):
    with client.app.state.sessions() as session:
        session.execute(update(User).where(User.username == username).values(is_active=False))
        session.commit()


def test_hu_rf05_01_ca01_ca03_ca04_acceso_anonimo_y_campos(client, auth):
    for name in ("A", "B", "C"):
        create(client, auth, f"Item {name}", is_public="true", quantity="4")
    create(client, auth, "Privado 1")
    create(client, auth, "Privado 2")

    response = showcase(client)

    assert response.status_code == 200
    body = response.json()
    assert set(body) == {"username", "total_public_items", "items"}
    assert body["username"] == "ana_01" and body["total_public_items"] == 3
    assert len(body["items"]) == 3
    for item in body["items"]:
        assert set(item) == {"id", "name", "category", "description", "image_url", "quantity"}
    assert "cost_price" not in response.text


def test_hu_rf05_01_ca02_ca08_solo_publicos_y_aislamiento(client, auth):
    create(client, auth, "Goku", is_public="true")
    create(client, auth, "Privado")
    other = register(client, "beto_02")
    create(client, other, "Vegeta", is_public="true")

    assert [i["name"] for i in showcase(client).json()["items"]] == ["Goku"]


def test_hu_rf05_01_ca05_ca06_ca15_inexistente_e_inactivo(client, auth):
    create(client, auth, "Goku", is_public="true")
    deactivate(client, "ana_01")

    missing = showcase(client, "no_existe")
    inactive = showcase(client)

    assert missing.status_code == inactive.status_code == 404
    assert missing.json() == inactive.json() == {"detail": "Vitrina no encontrada"}


def test_hu_rf05_01_ca07_sin_items_publicos(client, auth):
    create(client, auth, "Privado")
    assert showcase(client).json() == {"username": "ana_01", "total_public_items": 0, "items": []}


def test_hu_rf05_01_ca09_ca10_ca12_paginacion(client, auth):
    for number in range(1, 121):
        create(client, auth, f"Item {number:03}", is_public="true")

    first = showcase(client).json()
    second = showcase(client, query="?page=2&limit=50").json()
    last = showcase(client, query="?page=3").json()

    assert len(first["items"]) == 50 and len(second["items"]) == 50 and len(last["items"]) == 20
    assert first["total_public_items"] == second["total_public_items"] == 120
    ids = [i["id"] for i in first["items"]] + [i["id"] for i in second["items"]]
    assert len(set(ids)) == 100
    assert showcase(client, query="?page=5").json()["items"] == []
    assert showcase(client, query="?page=99999999999999999999").json()["items"] == []


@pytest.mark.parametrize(
    ("page", "limit", "code"),
    [
        ("1", "1", 200), ("1", "100", 200), ("1", "101", 422), ("0", "50", 422),
        ("-1", "50", 422), ("1", "0", 422), ("1", "abc", 422), ("abc", "50", 422),
        ("1.0", "50", 422), ("", "50", 422), ("1", "+5", 422),
    ],
)  # fmt: skip
def test_hu_rf05_01_ca11_valores_de_page_y_limit(client, auth, page, limit, code):
    response = showcase(client, query=f"?page={page}&limit={limit}")
    assert response.status_code == code
    if code == 422:
        assert isinstance(response.json()["detail"], list)


def test_hu_rf05_01_ca13_orden_mas_reciente_primero(client, auth):
    for name in "ABC":
        create(client, auth, name + name, is_public="true")
    assert [i["name"] for i in showcase(client).json()["items"]] == ["CC", "BB", "AA"]


@pytest.mark.parametrize(
    ("path", "code"),
    [("ANA_01", 200), ("%20ana_01%20", 200), ("a%20b", 404), ("x", 404), ("ana-01", 404)],
)
def test_hu_rf05_01_ca14_username_en_la_ruta(client, auth, path, code):
    response = showcase(client, path)
    assert response.status_code == code
    if code == 200:
        assert response.json()["username"] == "ana_01"


def test_hu_rf05_02_ca01_ca07_valor_por_defecto_y_sin_sesion(client, auth):
    assert client.get("/api/me/showcase-settings", headers=auth).json() == {"show_quantity": True}
    for method in (client.get, client.put):
        response = method("/api/me/showcase-settings")
        assert response.status_code == 401
        assert response.json() == {"detail": "No autenticado"}


def test_hu_rf05_02_ca02_a_ca06_cantidad_oculta_y_visible(client, auth):
    for name in ("A", "B", "C"):
        create(client, auth, name * 2, is_public="true", quantity="4")

    off = client.put("/api/me/showcase-settings", headers=auth, json={"show_quantity": False})
    assert off.status_code == 200 and off.json() == {"show_quantity": False}
    assert all("quantity" not in i for i in showcase(client).json()["items"])
    assert all("description" in i for i in showcase(client).json()["items"])

    on = client.put("/api/me/showcase-settings", headers=auth, json={"show_quantity": True})
    assert on.json() == {"show_quantity": True}
    assert [i["quantity"] for i in showcase(client).json()["items"]] == [4, 4, 4]


def test_hu_rf05_02_ca08_cada_usuario_su_opcion(client, auth):
    other = register(client, "beto_02")
    client.put("/api/me/showcase-settings", headers=auth, json={"show_quantity": False})
    assert client.get("/api/me/showcase-settings", headers=other).json() == {"show_quantity": True}


@pytest.mark.parametrize("body", [{"show_quantity": "si"}, {"show_quantity": 2}, {}, {"show_quantity": None}])
def test_hu_rf05_02_ca09_valor_invalido(client, auth, body):
    response = client.put("/api/me/showcase-settings", headers=auth, json=body)
    assert response.status_code == 422
    assert client.get("/api/me/showcase-settings", headers=auth).json() == {"show_quantity": True}
