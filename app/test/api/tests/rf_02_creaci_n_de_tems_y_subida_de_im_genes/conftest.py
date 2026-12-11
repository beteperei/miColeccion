import pytest

from clients import db


def state() -> tuple:
    """Lo que un rechazo no debe cambiar: filas de items y archivos guardados."""
    return db.items(), db.uploads()


@pytest.fixture(autouse=True)
def clean_uploads(clean_db):
    """Al terminar, borra solo los archivos que la prueba agrego a /uploads."""
    before = db.uploads()
    yield
    db.delete_uploads(db.uploads() - before)


@pytest.fixture
def unchanged(token):
    """Comprueba que la prueba no creo items ni archivos."""
    before = state()
    yield
    assert state() == before, "un rechazo creo items o archivos"
