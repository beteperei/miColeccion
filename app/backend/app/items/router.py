"""Rutas /api/items."""

from typing import Annotated

from fastapi import APIRouter, Depends, File, Form, HTTPException, Request, UploadFile, status

from app.auth.dependencies import current_user
from app.auth.schemas import ErrorResponse
from app.items import service
from app.items.schemas import (
    BooleanText,
    Category,
    Description,
    ItemResponse,
    Name,
    Price,
    Quantity,
)
from app.models import User

router = APIRouter(prefix="/api/items", tags=["items"])


# FastAPI trata un campo de formulario vacio como no enviado.
@router.post(
    "",
    status_code=status.HTTP_201_CREATED,
    response_model=ItemResponse,
    responses={
        400: {"model": ErrorResponse, "description": "Imagen no aceptada"},
        401: {"model": ErrorResponse, "description": "No autenticado"},
    },
)
def create_item(
    request: Request,
    user: Annotated[User, Depends(current_user)],
    name: Annotated[Name, Form()],
    category: Annotated[Category, Form()],
    cost_price: Annotated[Price, Form()],
    description: Annotated[Description | None, Form()] = None,
    quantity: Annotated[Quantity | None, Form()] = None,
    is_public: Annotated[BooleanText, Form()] = "false",
    image: Annotated[UploadFile | None, File()] = None,
) -> ItemResponse:
    upload = None
    if image is not None:
        # Un byte de mas basta para saber que supera el maximo.
        upload = (image.filename or "", image.file.read(service.MAX_IMAGE_BYTES + 1))
    try:
        item = service.create_item(
            request.app.state.sessions,
            request.app.state.settings.uploads_dir,
            user_id=user.id,
            name=name,
            category=category,
            description=description,
            cost_price=cost_price,
            quantity=quantity or 1,
            is_public=is_public == "true",
            image=upload,
        )
    except service.InvalidImageError as error:
        raise HTTPException(status.HTTP_400_BAD_REQUEST, detail=str(error)) from None
    return ItemResponse.model_validate(item)
