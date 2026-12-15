from dataclasses import replace

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import func, select, text

from app.main import create_app
from app.models import Item, User

from tests.test_items_list import create, register


def count(client, model):
    with client.app.state.sessions() as session:
        return session.scalar(select(func.count()).select_from(model))


def seed(client, query=""):
    return client.post(f"/api/test/seed{query}")


def png(client):
    return client.app.state.settings.uploads_dir


# HU-RF06-01
def test_hu_rf06_01_ca01_ca02_ca03_reset_vacia_todo(client):
    auth = register(client, "ana_01")
    register(client, "beto_02")
    for n in range(5):
        create(client, auth, f"I{n}")
    response = client.post("/api/test/reset")
    assert response.status_code == 200 and response.json() == {"status": "reset_complete"}
    assert count(client, User) == 0 and count(client, Item) == 0


def test_hu_rf06_01_ca04_ca06_secuencias_y_tokens(client):
    auth = register(client, "ana_01")
    create(client, auth, "Item x")
    client.post("/api/test/reset")
    assert client.post("/api/items", headers=auth, files={"name": (None, "Item a")}).status_code == 401
    new = register(client, "ana_01")
    item = create(client, new, "Item y")
    assert item["id"] == 1
    with client.app.state.sessions() as session:
        assert session.scalar(select(User.id)) == 1


def test_hu_rf06_01_ca05_limpia_uploads_conservando_placeholder(client):
    uploads = png(client)
    for name in ("a.png", "b.jpg", "c.webp"):
        (uploads / name).write_bytes(b"x")
    assert client.post("/api/test/reset").status_code == 200
    assert [p.name for p in uploads.iterdir()] == ["placeholder.png"]
    assert client.get("/static/placeholder.png").status_code == 200
    assert client.get("/static/a.png").status_code == 404


def test_hu_rf06_01_ca07_ca08_idempotente_sin_autenticacion(client):
    assert client.post("/api/test/reset").status_code == 200
    assert client.post("/api/test/reset").json() == {"status": "reset_complete"}


# HU-RF06-02
def test_hu_rf06_02_ca01_ca02_ca03_ca04_poblado_y_login(client):
    response = seed(client, "?username=qa_collector&items=100")
    assert response.status_code == 201
    assert response.json() == {
        "username": "qa_collector",
        "email": "qa_collector@example.com",
        "password": "TestPassword123!",
        "items_created": 100,
    }
    login = client.post(
        "/api/auth/login",
        json={"email": "qa_collector@example.com", "password": "TestPassword123!"},
    )
    assert login.status_code == 200 and login.json()["username"] == "qa_collector"
    body = client.get("/api/showcase/qa_collector?limit=100").json()
    assert body["total_public_items"] == 100
    assert all(i["quantity"] == 1 and i["image_url"] == "/static/placeholder.png" for i in body["items"])
    assert count(client, Item) == 100


@pytest.mark.parametrize(
    "items,code",
    [("0", 201), ("1", 201), ("10000", 201), ("10001", 422), ("-1", 422), ("1.5", 422), ("abc", 422)],
)
def test_hu_rf06_02_ca05_valores_de_items(client, items, code):
    assert seed(client, f"?username=qa_collector&items={items}").status_code == code


def test_hu_rf06_02_ca06_valores_por_defecto(client):
    body = seed(client).json()
    assert body["username"] == "qa_collector" and body["items_created"] == 100


@pytest.mark.parametrize(
    "username,code,saved",
    [
        ("ab", 422, None),
        ("abc", 201, "abc"),
        ("a" * 30, 201, "a" * 30),
        ("a" * 31, 422, None),
        ("Ana_01", 201, "ana_01"),
        ("%20ana_01%20", 201, "ana_01"),
        ("ana-01", 422, None),
        ("123", 422, None),
    ],
)
def test_hu_rf06_02_ca07_formato_de_username(client, username, code, saved):
    response = seed(client, f"?username={username}&items=1")
    assert response.status_code == code
    if saved:
        assert response.json()["username"] == saved
        with client.app.state.sessions() as session:
            assert session.scalar(select(User.username)) == saved


def test_hu_rf06_02_ca08_ca09_username_existente(client):
    seed(client, "?username=qa_collector&items=5")
    for name in ("qa_collector", "QA_Collector"):
        response = seed(client, f"?username={name}&items=10")
        assert response.status_code == 400
        assert response.json() == {"detail": "El nombre de usuario ya está registrado"}
    assert count(client, Item) == 5


def test_hu_rf06_02_ca10_ca11_ca12_datos_de_items_y_usuario(client):
    seed(client, "?username=qa_collector&items=6")
    with client.app.state.sessions() as session:
        items = session.scalars(select(Item).order_by(Item.id)).all()
        user = session.scalar(select(User))
    assert [i.name for i in items] == [f"Item {n}" for n in range(1, 7)]
    assert [i.category for i in items] == [
        "Figuras", "Cómics", "Cartas", "Videojuegos", "Otros", "Figuras",
    ]
    assert all(str(i.cost_price) == "10.00" and i.description is None for i in items)
    assert all(a.created_at < b.created_at for a, b in zip(items, items[1:]))
    assert user.is_active is True and user.show_quantity is True


def test_hu_rf06_02_ca12_sin_items(client):
    response = seed(client, "?username=qa_collector&items=0")
    assert response.status_code == 201 and response.json()["items_created"] == 0
    assert count(client, User) == 1 and count(client, Item) == 0


def test_hu_rf06_02_ca14_no_limpia_datos_previos(client):
    auth = register(client, "ana_01")
    create(client, auth, "Item a")
    create(client, auth, "Item b")
    assert seed(client, "?username=qa_collector&items=3").status_code == 201
    assert count(client, Item) == 5 and count(client, User) == 2


# HU-RF06-03
def test_hu_rf06_03_ca01_ca03_servicio_sano(client):
    response = client.get("/api/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "database": "connected"}


@pytest.mark.parametrize("env", ["development", "test", "production"])
def test_hu_rf06_03_ca02_disponible_en_todos_los_entornos(settings, env, monkeypatch):
    monkeypatch.setenv("JWT_SECRET", "x" * 32)
    with TestClient(create_app(replace(settings, env=env, jwt_secret="x" * 32))) as c:
        assert c.get("/api/health").status_code == 200


def test_hu_rf06_03_ca04_base_no_disponible(settings):
    bad = replace(settings, postgres_port=1)
    app = create_app(settings)
    with TestClient(app) as c:
        app.state.sessions = create_app(bad).state.sessions
        response = c.get("/api/health")
    assert response.status_code == 503
    assert response.json() == {"status": "error", "database": "disconnected"}


# HU-RF06-04
@pytest.mark.parametrize("env", ["development", "test"])
def test_hu_rf06_04_ca01_disponibles_en_entornos_no_productivos(settings, env):
    with TestClient(create_app(replace(settings, env=env))) as c:
        assert c.post("/api/test/reset").status_code == 200
        assert c.post("/api/test/seed?username=qa_user&items=1").status_code == 201


@pytest.mark.parametrize("env", ["production", "staging", "Production", ""])
def test_hu_rf06_04_ca02_ca03_ca04_ca05_ca06_otros_entornos_dan_404(settings, env):
    with TestClient(create_app(replace(settings, env="development"))) as c:
        auth = register(c, "ana_01")
        create(c, auth, "Item a")
    other = replace(settings, env=env, jwt_secret="x" * 32)
    with TestClient(create_app(other)) as c:
        for path in ("/api/test/reset", "/api/test/seed?username=qa_user&items=5"):
            response = c.post(path)
            assert response.status_code == 404
            assert response.json() == {"detail": "Not Found"}
        assert count(c, User) == 1 and count(c, Item) == 1


def test_hu_rf06_04_ca07_env_sin_definir_es_development(monkeypatch):
    from app.config import load_settings

    monkeypatch.delenv("ENV", raising=False)
    assert load_settings().env == "development"
