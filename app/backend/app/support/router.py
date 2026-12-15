"""Rutas /api/test (solo development y test) y /api/health (RF-06)."""

from typing import Annotated

from fastapi import APIRouter, HTTPException, Query, Request, status
from fastapi.responses import JSONResponse
from pydantic import AfterValidator, BaseModel
from sqlalchemy import text

from app.auth.schemas import ErrorResponse, normalize_username
from app.auth.service import DuplicateUserError
from app.support import service

MAX_SEED_ITEMS = 10000
DEFAULT_USERNAME = "qa_collector"
DEFAULT_ITEMS = 100

# `health` es público en todos los entornos; `test_router` solo se registra en development y test.
health_router = APIRouter(tags=["support"])
test_router = APIRouter(prefix="/api/test", tags=["support"])


class HealthResponse(BaseModel):
    status: str
    database: str


class ResetResponse(BaseModel):
    status: str


class SeedResponse(BaseModel):
    username: str
    email: str
    password: str
    items_created: int


@health_router.get(
    "/api/health",
    response_model=HealthResponse,
    responses={503: {"model": HealthResponse, "description": "Base de datos no disponible"}},
)
def health(request: Request):
    try:
        with request.app.state.sessions() as session:
            session.execute(text("SELECT 1"))
    except Exception:
        return JSONResponse(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            content={"status": "error", "database": "disconnected"},
        )
    return {"status": "ok", "database": "connected"}


@test_router.post("/reset", response_model=ResetResponse)
def reset(request: Request):
    """Sin autenticación. Borra físicamente usuarios, ítems y archivos subidos."""
    service.reset_data(request.app.state.sessions, request.app.state.settings.uploads_dir)
    return {"status": "reset_complete"}


@test_router.post(
    "/seed",
    response_model=SeedResponse,
    status_code=status.HTTP_201_CREATED,
    responses={400: {"model": ErrorResponse, "description": "El usuario ya existe"}},
)
def seed(
    request: Request,
    username: Annotated[str, AfterValidator(normalize_username)] = DEFAULT_USERNAME,
    items: Annotated[int, Query(ge=0, le=MAX_SEED_ITEMS)] = DEFAULT_ITEMS,
):
    """Sin autenticación. No limpia datos previos."""
    try:
        user = service.seed_data(request.app.state.sessions, username, items)
    except DuplicateUserError as error:
        raise HTTPException(status.HTTP_400_BAD_REQUEST, str(error)) from None
    return {
        "username": user.username,
        "email": user.email,
        "password": service.SEED_PASSWORD,
        "items_created": items,
    }
