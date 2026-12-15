"""JSON Schema de las respuestas de la vitrina, segun RF-05 seccion 3."""

from schemas.items import CATEGORIES

_ITEM = {
    "id": {"type": "integer"},
    "name": {"type": "string"},
    "category": {"enum": CATEGORIES},
    "description": {"type": ["string", "null"]},
    "image_url": {"type": "string", "pattern": "^/static/"},
}


def _item(*extra) -> dict:
    properties = {**_ITEM, **{name: {"type": "integer"} for name in extra}}
    return {"type": "object", "properties": properties, "required": list(properties),
            "additionalProperties": False}


def _showcase(item: dict) -> dict:
    return {
        "type": "object",
        "properties": {
            "username": {"type": "string"},
            "total_public_items": {"type": "integer", "minimum": 0},
            "items": {"type": "array", "items": item},
        },
        "required": ["username", "total_public_items", "items"],
        "additionalProperties": False,
    }


SHOWCASE_WITH_QUANTITY_200 = _showcase(_item("quantity"))
SHOWCASE_WITHOUT_QUANTITY_200 = _showcase(_item())
NOT_FOUND = {"detail": "Vitrina no encontrada"}
SETTINGS_200 = {
    "type": "object",
    "properties": {"show_quantity": {"type": "boolean"}},
    "required": ["show_quantity"],
    "additionalProperties": False,
}
