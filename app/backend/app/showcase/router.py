"""Rutas /api/showcase y /api/me/showcase-settings (RF-05)."""

from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, Query, Request, status

from app.auth.dependencies import current_user
from app.auth.schemas import ErrorResponse, normalize_username
from app.models import User
from app.showcase import service
from app.showcase.schemas import (
    DEFAULT_LIMIT,
    Limit,
    Page,
    ShowcaseItem,
    ShowcaseItemWithQuantity,
    ShowcaseResponse,
    ShowcaseSettings,
)

router = APIRouter(tags=["showcase"])

NOT_FOUND = "Vitrina no encontrada"


@router.get(
    "/api/showcase/{username}",
    response_model=ShowcaseResponse,
    responses={404: {"model": ErrorResponse, "description": NOT_FOUND}},
)
def get_showcase(
    request: Request,
    username: str,
    page: Annotated[Page, Query()] = "1",
    limit: Annotated[Limit, Query()] = str(DEFAULT_LIMIT),
) -> ShowcaseResponse:
    """Publico: sin `Authorization`. Un username invalido, inexistente o inactivo da 404."""
    try:
        normalized = normalize_username(username)
    except ValueError:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail=NOT_FOUND) from None
    # FastAPI no valida los valores por defecto: se convierten aqui.
    showcase = service.get_showcase(
        request.app.state.sessions, username=normalized, page=int(page), limit=int(limit)
    )
    if showcase is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail=NOT_FOUND)
    model = ShowcaseItemWithQuantity if showcase.show_quantity else ShowcaseItem
    return ShowcaseResponse(
        username=showcase.username,
        total_public_items=showcase.total_public_items,
        items=[model.model_validate(item, from_attributes=True) for item in showcase.items],
    )


_UNAUTHORIZED = {401: {"model": ErrorResponse, "description": "No autenticado"}}


@router.get("/api/me/showcase-settings", response_model=ShowcaseSettings, responses=_UNAUTHORIZED)
def get_settings(
    request: Request, user: Annotated[User, Depends(current_user)]
) -> ShowcaseSettings:
    return ShowcaseSettings(
        show_quantity=service.get_show_quantity(request.app.state.sessions, user.id)
    )


@router.put("/api/me/showcase-settings", response_model=ShowcaseSettings, responses=_UNAUTHORIZED)
def put_settings(
    request: Request,
    user: Annotated[User, Depends(current_user)],
    settings: ShowcaseSettings,
) -> ShowcaseSettings:
    return ShowcaseSettings(
        show_quantity=service.set_show_quantity(
            request.app.state.sessions, user.id, settings.show_quantity
        )
    )
