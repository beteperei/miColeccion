"""JSON Schema de cada respuesta, segun RF-01 seccion 3."""

TEXT = {"type": "string", "minLength": 1}


def _object(**properties) -> dict:
    return {
        "type": "object",
        "properties": properties,
        "required": list(properties),
        "additionalProperties": False,
    }


REGISTER_201 = _object(
    id={"type": "integer"}, username=TEXT, email=TEXT,
    access_token=TEXT, token_type={"const": "bearer"},
)
LOGIN_200 = _object(access_token=TEXT, token_type={"const": "bearer"}, username=TEXT)
ERROR = _object(detail=TEXT)
# Formato por defecto de FastAPI: lista de errores con la ubicacion del campo.
VALIDATION_422 = {
    "type": "object",
    "required": ["detail"],
    "properties": {
        "detail": {
            "type": "array",
            "minItems": 1,
            "items": {
                "type": "object",
                "required": ["loc", "msg", "type"],
                "properties": {"loc": {"type": "array"}, "msg": TEXT, "type": TEXT},
            },
        }
    },
}
