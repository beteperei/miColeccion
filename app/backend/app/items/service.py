"""Reglas de creacion de items."""

from decimal import Decimal
from pathlib import Path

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
