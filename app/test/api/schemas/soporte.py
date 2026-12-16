"""JSON Schema de las respuestas de RF-06 seccion 3."""

from schemas.auth import ERROR, VALIDATION_422  # noqa: F401

RESET_200 = {"type": "object", "properties": {"status": {"const": "reset_complete"}},
             "required": ["status"], "additionalProperties": False}
SEED_201 = {
    "type": "object",
    "properties": {"username": {"type": "string"}, "email": {"type": "string"},
                   "password": {"type": "string"}, "items_created": {"type": "integer"}},
    "required": ["username", "email", "password", "items_created"],
    "additionalProperties": False,
}
HEALTH_200 = {"type": "object", "properties": {"status": {"const": "ok"}, "database": {"const": "connected"}},
              "required": ["status", "database"], "additionalProperties": False}
HEALTH_503 = {"type": "object", "properties": {"status": {"const": "error"}, "database": {"const": "disconnected"}},
              "required": ["status", "database"], "additionalProperties": False}
NOT_FOUND = {"detail": "Not Found"}
DUPLICATE = {"detail": "El nombre de usuario ya está registrado"}
