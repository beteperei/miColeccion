"""JSON Schema de las respuestas de items, segun RF-02 seccion 3."""

CATEGORIES = ["Figuras", "Cómics", "Cartas", "Videojuegos", "Otros"]
UUID_URL = r"^/static/[0-9a-fA-F]{8}-?[0-9a-fA-F]{4}-?[0-9a-fA-F]{4}-?[0-9a-fA-F]{4}-?[0-9a-fA-F]{12}\.(?i:jpg|jpeg|png|webp)$"

_PROPERTIES = {
    "id": {"type": "integer"},
    "name": {"type": "string"},
    "category": {"enum": CATEGORIES},
    "description": {"type": ["string", "null"]},
    "cost_price": {"type": "number"},
    "quantity": {"type": "integer"},
    "is_public": {"type": "boolean"},
    "image_url": {"type": "string", "pattern": "^/static/"},
    "created_at": {"type": "string", "minLength": 1},
}
ITEM_201 = {
    "type": "object",
    "properties": _PROPERTIES,
    "required": list(_PROPERTIES),
    "additionalProperties": False,
}
