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

# RF-03 seccion 3. Cada elemento de `items` tiene los mismos campos que el 201.
LIST_200 = {
    "type": "object",
    "properties": {
        "metrics": {
            "type": "object",
            "properties": {
                "total_items": {"type": "integer", "minimum": 0},
                "total_investment": {"type": "number", "minimum": 0},
            },
            "required": ["total_items", "total_investment"],
            "additionalProperties": False,
        },
        "items": {"type": "array", "items": ITEM_201},
        "total_results": {"type": "integer", "minimum": 0},
        "page": {"type": "integer", "minimum": 1},
        "limit": {"enum": [5, 10, 25, 50]},
    },
    "required": ["metrics", "items", "total_results", "page", "limit"],
    "additionalProperties": False,
}
