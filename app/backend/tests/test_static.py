from fastapi.testclient import TestClient

from app.main import create_app

PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"


def test_hu_rnf01_03_ca03_entrega_un_archivo_guardado(client, settings):
    (settings.uploads_dir / "foto.png").write_bytes(b"contenido de la foto")

    response = client.get("/static/foto.png")

    assert response.status_code == 200
    assert response.content == b"contenido de la foto"


def test_hu_rnf01_03_ca04_archivo_inexistente_devuelve_404(client):
    assert client.get("/static/no_existe.png").status_code == 404


def test_hu_rnf01_03_ca04_no_entrega_archivos_fuera_de_uploads(client, settings):
    (settings.uploads_dir.parent / "secreto.txt").write_text("secreto")

    assert client.get("/static/%2e%2e/secreto.txt").status_code == 404
    assert client.get("/static/..%2fsecreto.txt").status_code == 404


def test_hu_rnf01_03_ca05_placeholder_disponible_desde_cero(client):
    response = client.get("/static/placeholder.png")

    assert response.status_code == 200
    assert response.headers["content-type"] == "image/png"
    assert response.content.startswith(PNG_SIGNATURE)


def test_hu_rnf01_03_ca02_el_arranque_no_sobrescribe_archivos(settings):
    settings.uploads_dir.mkdir(parents=True)
    (settings.uploads_dir / "placeholder.png").write_bytes(b"ya existia")

    with TestClient(create_app(settings)) as client:
        assert client.get("/static/placeholder.png").content == b"ya existia"
