"""Datos de entrada y salida de los items, con las reglas de RF-02 y RF-03."""

import re
from datetime import datetime
from decimal import ROUND_HALF_UP, Decimal
from typing import Annotated, Literal

from pydantic import AfterValidator, BaseModel, ConfigDict, WithJsonSchema

# Solo digitos ASCII y punto decimal opcional: sin signo, coma, exponente, NaN ni Infinity.
PRICE_PATTERN = re.compile(r"[0-9]+(?:\.[0-9]*)?|\.[0-9]+")
QUANTITY_PATTERN = re.compile(r"[0-9]+")
MAX_PRICE = Decimal("99999999.99")
CENT = Decimal("0.01")
MAX_QUANTITY = 9999
PAGE_SIZES = (5, 10, 25, 50)


def _reject_nul(value: str) -> str:
    # PostgreSQL no puede guardar el caracter nulo en un texto.
    if "\x00" in value:
        raise ValueError("No puede contener el caracter nulo")
    return value


def normalize_name(value: str) -> str:
    name = _reject_nul(value.strip())
    if not 2 <= len(name) <= 100:
        raise ValueError("Debe tener entre 2 y 100 caracteres")
    return name


def normalize_description(value: str) -> str | None:
    # Cada salto de linea cuenta y se guarda como un solo caracter.
    unified = value.replace("\r\n", "\n").replace("\r", "\n")
    description = _reject_nul(unified.strip())
    if len(description) > 500:
        raise ValueError("No puede superar los 500 caracteres")
    return description or None


def parse_price(value: str) -> Decimal:
    text = value.strip()
    if not PRICE_PATTERN.fullmatch(text):
        raise ValueError("Debe ser un numero con punto decimal opcional")
    price = Decimal(text)
    # El maximo se comprueba sobre el valor enviado, antes de redondear.
    if price > MAX_PRICE:
        raise ValueError(f"No puede superar {MAX_PRICE}")
    return price.quantize(CENT, rounding=ROUND_HALF_UP)


def parse_quantity(value: str) -> int:
    if not QUANTITY_PATTERN.fullmatch(value) or not 1 <= int(value) <= MAX_QUANTITY:
        raise ValueError(f"Debe ser un entero entre 1 y {MAX_QUANTITY}")
    return int(value)


def parse_page(value: str) -> int:
    # Solo digitos: sin signo, espacios ni punto decimal.
    if not QUANTITY_PATTERN.fullmatch(value) or int(value) < 1:
        raise ValueError("Debe ser un entero desde 1")
    return int(value)


def parse_limit(value: str) -> int:
    if not QUANTITY_PATTERN.fullmatch(value) or int(value) not in PAGE_SIZES:
        raise ValueError(f"Debe ser uno de estos valores: {', '.join(map(str, PAGE_SIZES))}")
    return int(value)


# Se reciben como texto para validarlos de forma estricta; en /docs figuran como enteros.
Page = Annotated[str, AfterValidator(parse_page), WithJsonSchema({"type": "integer", "minimum": 1})]
Limit = Annotated[
    str,
    AfterValidator(parse_limit),
    WithJsonSchema({"type": "integer", "enum": list(PAGE_SIZES)}),
]
Name = Annotated[str, AfterValidator(normalize_name)]
Description = Annotated[str, AfterValidator(normalize_description)]
Price = Annotated[str, AfterValidator(parse_price)]
Quantity = Annotated[str, AfterValidator(parse_quantity)]
Category = Literal["Figuras", "Cómics", "Cartas", "Videojuegos", "Otros"]
# En los filtros, el texto vacio equivale a no filtrar.
CategoryFilter = Category | Literal[""]
BooleanText = Literal["true", "false"]


class ItemResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    category: str
    description: str | None
    cost_price: float
    quantity: int
    is_public: bool
    image_url: str
    created_at: datetime


class Metrics(BaseModel):
    total_items: int
    total_investment: float


class ItemListResponse(BaseModel):
    metrics: Metrics
    items: list[ItemResponse]
    total_results: int
    page: int
    limit: int
