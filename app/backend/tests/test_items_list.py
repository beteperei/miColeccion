from datetime import datetime, timedelta, timezone

import jwt
import pytest
from sqlalchemy import update

from app.models import User


def register(client, username):
    response = client.post(
        "/api/auth/register",
        json={"username": username, "email": f"{username}@example.com", "password": "Clave123"},
    )
    assert response.status_code == 201
    return {"Authorization": f"Bearer {response.json()['access_token']}"}


@pytest.fixture
def auth(client):
    return register(client, "ana_01")


def create(client, headers, name="Item", category="Figuras", cost_price="1.00", **extra):
    data = {"name": name, "category": category, "cost_price": cost_price, **extra}
    response = client.post(
        "/api/items", headers=headers, files=[(k, (None, v)) for k, v in data.items()]
    )
    assert response.status_code == 201, response.text
    return response.json()


def numbered(client, headers, amount):
    for number in range(1, amount + 1):
        create(client, headers, f"Item {number:02}")


def listing(client, headers, query=""):
    response = client.get(f"/api/items?{query}", headers=headers)
    assert response.status_code == 200, response.text
    return response.json()


def names(body):
    return [item["name"] for item in body["items"]]


def test_hu_rf03_01_ca01_ca05_items_publicos_y_privados_con_sus_campos(client, auth):
    public = create(client, auth, "Goku", is_public="true", description="Nueva")
    private = create(client, auth, "Vegeta")

    body = listing(client, auth)

    assert set(body) == {"metrics", "items", "total_results", "page", "limit"}
    assert body["items"] == [public, private]


def test_hu_rf03_01_ca02_ca03_aislamiento_y_usuario_sin_items(client, auth):
    other = register(client, "beto_02")
    assert listing(client, auth)["items"] == []
    for name in ("Naruto", "Luffy", "Zoro"):
        create(client, other, name)
    create(client, auth, "Goku")

    assert names(listing(client, auth)) == ["Goku"]


def test_hu_rf03_01_ca04_rechazo_sin_token_valido(client, auth, settings):
    def token(secret, exp):
        payload = {"user_id": 1, "username": "ana_01", "exp": exp}
        return jwt.encode(payload, secret, algorithm="HS256")

    future = datetime.now(timezone.utc) + timedelta(hours=1)
    past = datetime.now(timezone.utc) - timedelta(hours=1)
    headers = [
        {},
        {"Authorization": "Bearer abc"},
        {"Authorization": f"Bearer {token(settings.jwt_secret, past)}"},
        {"Authorization": f"Bearer {token('otra-clave-distinta-de-32-caracteres!!', future)}"},
    ]
    # El 401 gana al 422 de los parametros.
    responses = [client.get("/api/items?limit=7", headers=value) for value in headers]
    with client.app.state.sessions() as session:
        session.execute(update(User).values(is_active=False))
        session.commit()
    responses.append(client.get("/api/items", headers=auth))

    for response in responses:
        assert response.status_code == 401
        assert response.json() == {"detail": "No autenticado"}


def test_hu_rf03_01_ca06_orden_sin_mayusculas_ni_tildes(client, auth):
    for name in ("casa", "Botón", "árbol", "Ñandú", "Oso", "Casa"):
        create(client, auth, name)

    assert names(listing(client, auth)) == ["árbol", "Botón", "casa", "Casa", "Ñandú", "Oso"]


def test_hu_rf03_01_ca07_ca09_ca10_paginacion(client, auth):
    numbered(client, auth, 12)

    first = listing(client, auth)
    second = listing(client, auth, "page=2")

    assert names(first) == [f"Item {n:02}" for n in range(1, 11)]
    assert (first["total_results"], first["page"], first["limit"]) == (12, 1, 10)
    assert names(second) == ["Item 11", "Item 12"]
    assert second["total_results"] == 12
    for page in ("3", "99999999999999999999999999"):
        body = listing(client, auth, f"page={page}")
        assert (body["items"], body["total_results"]) == ([], 12)


@pytest.mark.parametrize("limit", [5, 10, 25, 50])
def test_hu_rf03_01_ca08_tamanos_permitidos(client, auth, limit):
    numbered(client, auth, 51)

    body = listing(client, auth, f"limit={limit}")

    assert (len(body["items"]), body["limit"]) == (limit, limit)


@pytest.mark.parametrize(
    "query",
    [
        "limit=0", "limit=4", "limit=11", "limit=20", "limit=51", "limit=100", "limit=abc",
        "limit=10.0", "limit=", "page=0", "page=-1", "page=1.5", "page=abc", "page=",
        "page=1.0", "page=%2B1", "page=%201", "page=" + "9" * 5000,
    ],
)
def test_hu_rf03_01_ca11_parametros_de_paginacion_invalidos(client, auth, query):
    assert client.get(f"/api/items?{query}", headers=auth).status_code == 422


def test_hu_rf03_02_ca01_ca02_ca03_ca04_metricas(client, auth):
    other = register(client, "beto_02")
    create(client, other, cost_price="100.00", quantity="4")
    assert listing(client, auth)["metrics"] == {"total_items": 0, "total_investment": 0}

    create(client, auth, cost_price="45.50", quantity="3")
    create(client, auth, cost_price="10.00", quantity="2")
    assert listing(client, auth)["metrics"] == {"total_items": 5, "total_investment": 156.5}

    create(client, auth, cost_price="0.10")
    create(client, auth, cost_price="0.20")
    assert listing(client, auth)["metrics"] == {"total_items": 7, "total_investment": 156.8}


def test_hu_rf03_02_ca02_suma_decimal_exacta(client, auth):
    create(client, auth, cost_price="0.10")
    create(client, auth, cost_price="0.20")

    assert listing(client, auth)["metrics"]["total_investment"] == 0.3


def test_hu_rf03_02_ca05_la_paginacion_no_cambia_las_metricas(client, auth):
    numbered(client, auth, 12)

    body = listing(client, auth, "page=2&limit=5")

    assert body["metrics"] == {"total_items": 12, "total_investment": 12}


@pytest.fixture
def collection(client, auth):
    create(client, auth, "Goku SSJ", "Figuras")
    create(client, auth, "Gokú Ultra", "Cartas")
    create(client, auth, "Vegeta", "Figuras")
    return auth


@pytest.mark.parametrize(
    "query,expected",
    [
        ("search=gOkU", ["Goku SSJ", "Gokú Ultra"]),
        ("search=Gokú", ["Goku SSJ", "Gokú Ultra"]),
        ("category=Figuras", ["Goku SSJ", "Vegeta"]),
        ("search=gok&category=Figuras", ["Goku SSJ"]),
        ("search=zzz", []),
        ("search=%20%20vege%20%20", ["Vegeta"]),
        ("search=", ["Goku SSJ", "Gokú Ultra", "Vegeta"]),
        ("search=%20%20%20", ["Goku SSJ", "Gokú Ultra", "Vegeta"]),
        ("category=", ["Goku SSJ", "Gokú Ultra", "Vegeta"]),
        ("search=%25", []),
        ("search=_", []),
        ("search=%5C", []),
        ("search=%00", []),
        ("search=%27%20OR%20%271%27%3D%271", []),
    ],
)
def test_hu_rf03_03_busqueda_y_filtro(client, collection, query, expected):
    body = listing(client, collection, query)

    assert names(body) == expected
    assert body["total_results"] == len(expected)
    assert body["metrics"] == listing(client, collection)["metrics"]


@pytest.mark.parametrize(
    "search,expected",
    [("muneco", "Muñeco"), ("MUÑ", "Muñeco"), ("100%_", "Set 100%_new"), ("％", None)],
)
def test_hu_rf03_03_ca07_ca10_tildes_y_comodines(client, auth, search, expected):
    for name in ("Muñeco", "Set 100%_new", "Set 1000 new"):
        create(client, auth, name)

    response = client.get("/api/items", headers=auth, params={"search": search})

    # El porcentaje de ancho completo equivale a "%", y se busca como texto.
    assert names(response.json()) == ([expected] if expected else ["Set 100%_new"])


@pytest.mark.parametrize("category", ["Monedas", "figuras", "Comics", "%20"])
def test_hu_rf03_03_ca06_ca12_categoria_invalida(client, auth, category):
    assert client.get(f"/api/items?category={category}", headers=auth).status_code == 422


def test_hu_rf03_openapi_documenta_los_parametros(client):
    operation = client.get("/openapi.json").json()["paths"]["/api/items"]["get"]
    schemas = {item["name"]: item["schema"] for item in operation["parameters"]}

    assert set(schemas) == {"search", "category", "page", "limit"}
    assert schemas["page"]["type"] == "integer"
    assert schemas["limit"]["enum"] == [5, 10, 25, 50]
