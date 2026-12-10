"""Formato de los errores de validacion."""

from fastapi import Request
from fastapi.encoders import jsonable_encoder
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse


async def validation_error_handler(_: Request, error: RequestValidationError) -> JSONResponse:
    """422 con el formato de FastAPI, sin `input`: devolveria la contrasena enviada."""
    details = [{k: v for k, v in item.items() if k != "input"} for item in error.errors()]
    return JSONResponse(status_code=422, content={"detail": jsonable_encoder(details)})
