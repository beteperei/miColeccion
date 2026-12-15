"""Reglas de creacion y consulta de items."""

from dataclasses import dataclass
from decimal import Decimal
from pathlib import Path

from sqlalchemy import ColumnElement, false, func, select
from sqlalchemy.orm import Session, sessionmaker

from app import storage
from app.items.images import FORMATS_BY_EXTENSION, is_valid_image
from app.models import Item

MAX_IMAGE_BYTES = 5 * 1024 * 1024
UNSUPPORTED_FORMAT = "Formato de imagen no soportado"


class InvalidImageError(Exception):
    """La imagen no se acepta. El mensaje es para el usuario."""


def create_item(
    sessions: sessionmaker[Session],
    uploads_dir: Path,
    *,
    user_id: int,
    name: str,
    category: str,
    description: str | None,
    cost_price: Decimal,
    quantity: int,
    is_public: bool,
    image: tuple[str, bytes] | None,
) -> Item:
    """`image` es (nombre del archivo, contenido). Si algo falla no queda item ni archivo."""
    image_url = _store_image(uploads_dir, image)
    item = Item(
        user_id=user_id,
        name=name,
        category=category,
        description=description,
        cost_price=cost_price,
        quantity=quantity,
        is_public=is_public,
        image_url=image_url,
    )
    try:
        with sessions() as session:
            session.add(item)
            session.commit()
            session.refresh(item)
    except Exception:
        if image_url != storage.PLACEHOLDER_URL:
            storage.delete_upload(uploads_dir, image_url)
        raise
    return item


@dataclass(frozen=True)
class Inventory:
    """Una pagina de items y las metricas de todo el inventario del usuario."""

    total_items: int
    total_investment: Decimal
    items: list[Item]
    total_results: int


def list_items(
    sessions: sessionmaker[Session],
    *,
    user_id: int,
    search: str,
    category: str,
    page: int,
    limit: int,
) -> Inventory:
    owned = Item.user_id == user_id
    conditions = [owned]
    if category:
        conditions.append(Item.category == category)
    if text := search.strip():
        conditions.append(_name_contains(text))
    offset = (page - 1) * limit

    with sessions() as session:
        # Las metricas no dependen de la busqueda, la categoria ni la pagina.
        total_items, total_investment = session.execute(
            select(
                func.coalesce(func.sum(Item.quantity), 0),
                func.coalesce(func.sum(Item.cost_price * Item.quantity), 0),
            ).where(owned)
        ).one()
        total_results = session.scalar(select(func.count()).select_from(Item).where(*conditions))
        items = []
        # Fuera de rango no se consulta: un `page` enorme desbordaria el OFFSET.
        if offset < total_results:
            query = (
                select(Item)
                .where(*conditions)
                .order_by(_plain(Item.name).collate("C"), Item.id)
                .offset(offset)
                .limit(limit)
            )
            items = list(session.scalars(query))
    return Inventory(total_items, total_investment, items, total_results)


def _plain(value) -> ColumnElement[str]:
    """Texto sin tildes ni mayusculas (la enie equivale a n)."""
    return func.lower(func.unaccent(value))


def _name_contains(text: str) -> ColumnElement[bool]:
    # PostgreSQL no admite el caracter nulo: ningun nombre puede contenerlo.
    if "\x00" in text:
        return false()
    # strpos y no LIKE: `%`, `_` y `\` se buscan como texto.
    return func.strpos(_plain(Item.name), _plain(text)) > 0


class ItemNotFoundError(Exception):
    """El item no existe."""


class ItemForbiddenError(Exception):
    """El item es de otro usuario."""


def check_ownership(sessions: sessionmaker[Session], item_id: int, user_id: int) -> None:
    """Lanza ItemNotFoundError si no existe e ItemForbiddenError si es de otro usuario."""
    with sessions() as session:
        owner = session.scalar(select(Item.user_id).where(Item.id == item_id))
    if owner is None:
        raise ItemNotFoundError
    if owner != user_id:
        raise ItemForbiddenError


def update_item(
    sessions: sessionmaker[Session],
    uploads_dir: Path,
    *,
    item_id: int,
    user_id: int,
    changes: dict,
    image: tuple[str, bytes] | None,
) -> Item:
    """Actualiza solo las claves de `changes`. Si hay imagen valida reemplaza la anterior y
    borra su archivo. Si algo falla no cambia el item ni quedan archivos nuevos."""
    new_url = _store_image(uploads_dir, image) if image and image[1] else None
    try:
        with sessions() as session:
            # El bloqueo evita que dos ediciones simultaneas borren el mismo archivo.
            item = session.scalar(select(Item).where(Item.id == item_id).with_for_update())
            if item is None:
                raise ItemNotFoundError
            if item.user_id != user_id:
                raise ItemForbiddenError
            for field, value in changes.items():
                setattr(item, field, value)
            old_url = item.image_url
            if new_url:
                item.image_url = new_url
            session.commit()
            session.refresh(item)
    except Exception:
        if new_url:
            storage.delete_upload(uploads_dir, new_url)
        raise
    if new_url and old_url != storage.PLACEHOLDER_URL:
        storage.delete_upload(uploads_dir, old_url)
    return item


def delete_item(
    sessions: sessionmaker[Session], uploads_dir: Path, *, item_id: int, user_id: int
) -> None:
    """Borra el item y su archivo de imagen (nunca el placeholder)."""
    with sessions() as session:
        item = session.scalar(select(Item).where(Item.id == item_id).with_for_update())
        if item is None:
            raise ItemNotFoundError
        if item.user_id != user_id:
            raise ItemForbiddenError
        image_url = item.image_url
        session.delete(item)
        session.commit()
    if image_url != storage.PLACEHOLDER_URL:
        storage.delete_upload(uploads_dir, image_url)


def _store_image(uploads_dir: Path, image: tuple[str, bytes] | None) -> str:
    # Un archivo de 0 bytes se trata como sin imagen, sea cual sea su extension.
    if image is None or not image[1]:
        return storage.PLACEHOLDER_URL
    filename, content = image
    _, dot, extension = filename.rpartition(".")
    extension = extension.lower()
    if not dot or extension not in FORMATS_BY_EXTENSION:
        raise InvalidImageError(UNSUPPORTED_FORMAT)
    if len(content) > MAX_IMAGE_BYTES:
        raise InvalidImageError("La imagen supera el máximo de 5 MB")
    if not is_valid_image(content, extension):
        raise InvalidImageError(UNSUPPORTED_FORMAT)
    return storage.save_upload(uploads_dir, content, extension)
