"""Rutas /api/items."""

from typing import Annotated, Any

from fastapi import (
    APIRouter,
    Depends,
    File,
    Form,
    HTTPException,
    Path,
    Query,
    Request,
    Response,
    UploadFile,
    status,
)
from fastapi.exceptions import RequestValidationError

from app.auth.dependencies import current_user
from app.auth.schemas import ErrorResponse
from app.items import service
from app.items.schemas import (
    BooleanText,
    Category,
    CategoryFilter,
    Description,
    ItemListResponse,
    ItemResponse,
    Limit,
    Metrics,
    Name,
    Page,
    Price,
    Quantity,
)
from app.models import User

router = APIRouter(prefix="/api/items", tags=["items"])


@router.get(
    "",
    response_model=ItemListResponse,
    responses={401: {"model": ErrorResponse, "description": "No autenticado"}},
)
def list_items(
    request: Request,
    user: Annotated[User, Depends(current_user)],
    search: Annotated[str, Query()] = "",
    category: Annotated[CategoryFilter, Query()] = "",
    page: Annotated[Page, Query()] = "1",
    limit: Annotated[Limit, Query()] = "10",
) -> ItemListResponse:
    # FastAPI no valida los valores por defecto: se convierten aqui.
    page_number, page_size = int(page), int(limit)
    inventory = service.list_items(
        request.app.state.sessions,
        user_id=user.id,
        search=search,
        category=category,
        page=page_number,
        limit=page_size,
    )
    return ItemListResponse(
        metrics=Metrics(
            total_items=inventory.total_items,
            total_investment=float(inventory.total_investment),
        ),
        items=[ItemResponse.model_validate(item) for item in inventory.items],
        total_results=inventory.total_results,
        page=page_number,
        limit=page_size,
    )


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


FORBIDDEN = "No tienes permiso sobre este ítem"
NOT_FOUND = "Ítem no encontrado"
_ITEM_ERRORS = {
    403: {"model": ErrorResponse, "description": FORBIDDEN},
    404: {"model": ErrorResponse, "description": NOT_FOUND},
}
# El tope evita un desbordamiento del entero de PostgreSQL: un id mayor no puede existir.
ItemId = Annotated[int, Path(ge=1, le=2_147_483_647)]


def owned_item_id(
    request: Request, item_id: ItemId, user: Annotated[User, Depends(current_user)]
) -> int:
    """Precedencia de errores: 401, 422 del id, 404, 403 y despues el resto de la peticion."""
    try:
        service.check_ownership(request.app.state.sessions, item_id, user.id)
    except service.ItemNotFoundError:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail=NOT_FOUND) from None
    except service.ItemForbiddenError:
        raise HTTPException(status.HTTP_403_FORBIDDEN, detail=FORBIDDEN) from None
    return item_id


async def sent_fields(request: Request) -> dict[str, Any]:
    """Campos del formulario tal como llegaron: FastAPI no distingue "" de no enviado."""
    form = await request.form()
    return dict(form)


@router.put(
    "/{item_id}",
    response_model=ItemResponse,
    responses={
        400: {"model": ErrorResponse, "description": "Imagen no aceptada"},
        401: {"model": ErrorResponse, "description": "No autenticado"},
        **_ITEM_ERRORS,
    },
)
def update_item(
    request: Request,
    user: Annotated[User, Depends(current_user)],
    item_id: Annotated[int, Depends(owned_item_id)],
    sent: Annotated[dict[str, Any], Depends(sent_fields)],
    name: Annotated[Name | None, Form()] = None,
    category: Annotated[Category | None, Form()] = None,
    description: Annotated[Description | None, Form()] = None,
    cost_price: Annotated[Price | None, Form()] = None,
    quantity: Annotated[Quantity | None, Form()] = None,
    is_public: Annotated[BooleanText | None, Form()] = None,
    image: Annotated[UploadFile | None, File()] = None,
) -> ItemResponse:
    """Actualizacion parcial: lo que no se envia (o llega vacio) conserva su valor, salvo
    `description`, que vacia pasa a null. `quantity` vacia es un error."""
    if sent.get("quantity") == "":
        raise RequestValidationError(
            [{"type": "value_error", "loc": ("body", "quantity"), "msg": "Campo requerido"}]
        )
    changes = {
        field: value
        for field, value in {
            "name": name,
            "category": category,
            "cost_price": cost_price,
            "quantity": quantity,
            "is_public": None if is_public is None else is_public == "true",
        }.items()
        if value is not None
    }
    if "description" in sent:
        changes["description"] = description
    upload = None
    if image is not None:
        upload = (image.filename or "", image.file.read(service.MAX_IMAGE_BYTES + 1))
    try:
        item = service.update_item(
            request.app.state.sessions,
            request.app.state.settings.uploads_dir,
            item_id=item_id,
            user_id=user.id,
            changes=changes,
            image=upload,
        )
    except service.InvalidImageError as error:
        raise HTTPException(status.HTTP_400_BAD_REQUEST, detail=str(error)) from None
    except service.ItemNotFoundError:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail=NOT_FOUND) from None
    except service.ItemForbiddenError:
        raise HTTPException(status.HTTP_403_FORBIDDEN, detail=FORBIDDEN) from None
    return ItemResponse.model_validate(item)


@router.delete(
    "/{item_id}",
    status_code=status.HTTP_204_NO_CONTENT,
    responses={401: {"model": ErrorResponse, "description": "No autenticado"}, **_ITEM_ERRORS},
)
def delete_item(
    request: Request,
    user: Annotated[User, Depends(current_user)],
    item_id: Annotated[int, Depends(owned_item_id)],
) -> Response:
    try:
        service.delete_item(
            request.app.state.sessions,
            request.app.state.settings.uploads_dir,
            item_id=item_id,
            user_id=user.id,
        )
    except service.ItemNotFoundError:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail=NOT_FOUND) from None
    except service.ItemForbiddenError:
        raise HTTPException(status.HTTP_403_FORBIDDEN, detail=FORBIDDEN) from None
    return Response(status_code=status.HTTP_204_NO_CONTENT)
