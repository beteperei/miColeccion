"""Datos de la vitrina publica (RF-05). Ningun modelo incluye `cost_price`."""

from typing import Annotated

from pydantic import AfterValidator, BaseModel, StrictBool, WithJsonSchema

from app.items.schemas import parse_page

MAX_LIMIT = 100
DEFAULT_LIMIT = 50


def parse_showcase_limit(value: str) -> int:
    # Solo digitos: sin signo, espacios ni punto decimal.
    if not value.isascii() or not value.isdigit() or not 1 <= int(value) <= MAX_LIMIT:
        raise ValueError(f"Debe ser un entero de 1 a {MAX_LIMIT}")
    return int(value)


# Se reciben como texto para validarlos de forma estricta; en /docs figuran como enteros.
Page = Annotated[str, AfterValidator(parse_page), WithJsonSchema({"type": "integer", "minimum": 1})]
Limit = Annotated[
    str,
    AfterValidator(parse_showcase_limit),
    WithJsonSchema({"type": "integer", "minimum": 1, "maximum": MAX_LIMIT}),
]

class ShowcaseItem(BaseModel):
    id: int
    name: str
    category: str
    description: str | None
    image_url: str


class ShowcaseItemWithQuantity(ShowcaseItem):
    quantity: int


class ShowcaseResponse(BaseModel):
    username: str
    total_public_items: int
    items: list[ShowcaseItemWithQuantity | ShowcaseItem]


class ShowcaseSettings(BaseModel):
    # Estricto: "si" o 2 no se convierten en booleano.
    show_quantity: StrictBool
