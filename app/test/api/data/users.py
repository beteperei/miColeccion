"""Datos de prueba."""

ANA = {"username": "ana_01", "email": "ana@example.com", "password": "Clave123"}
CREDENTIALS = {"email": ANA["email"], "password": ANA["password"]}


def user(**changes) -> dict:
    return {**ANA, **changes}


def email_of_length(length: int) -> str:
    """Email de formato valido: parte local de 64 y etiquetas de dominio de hasta 63."""
    email = f"{'a' * 64}@{'b' * 63}.{'c' * 63}.{'d' * (length - 197)}.com"
    assert len(email) == length
    return email
