"""Datos de prueba de items."""

BOB = {"username": "bob_01", "email": "bob@example.com", "password": "Clave123"}

ITEM = {"name": "Goku SSJ", "category": "Figuras", "cost_price": "45.50"}
PLACEHOLDER = "/static/placeholder.png"

UNAUTHORIZED = {"detail": "No autenticado"}
BAD_FORMAT = {"detail": "Formato de imagen no soportado"}
TOO_BIG = {"detail": "La imagen supera el máximo de 5 MB"}


def item(**changes) -> dict:
    """Campos validos; un valor None quita el campo."""
    return {k: v for k, v in {**ITEM, **changes}.items() if v is not None}
