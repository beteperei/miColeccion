"""Estado de la base y de /uploads, para comprobar que un rechazo no cambia nada."""

from clients import db


def row(item_id: int) -> dict:
    return next(r for r in db.items() if r["id"] == item_id)


def state() -> tuple:
    """Lo que un rechazo no debe cambiar: filas de items y archivos guardados."""
    return db.items(), db.uploads()
