"""Consulta de la vitrina publica y de su configuracion."""

from dataclasses import dataclass

from sqlalchemy import func, select
from sqlalchemy.orm import Session, sessionmaker

from app.models import Item, User


@dataclass(frozen=True)
class Showcase:
    username: str
    show_quantity: bool
    total_public_items: int
    items: list[Item]


def get_showcase(
    sessions: sessionmaker[Session], *, username: str, page: int, limit: int
) -> Showcase | None:
    """Pagina de items publicos de un usuario activo; None si no existe o esta inactivo."""
    with sessions() as session:
        user = session.execute(
            select(User.id, User.show_quantity).where(User.username == username, User.is_active)
        ).one_or_none()
        if user is None:
            return None
        user_id, show_quantity = user
        public = (Item.user_id == user_id, Item.is_public)
        total = session.scalar(select(func.count()).select_from(Item).where(*public))
        offset = (page - 1) * limit
        items = []
        # Fuera de rango no se consulta: un `page` enorme desbordaria el OFFSET.
        if offset < total:
            query = (
                select(Item)
                .where(*public)
                .order_by(Item.created_at.desc(), Item.id.desc())
                .offset(offset)
                .limit(limit)
            )
            items = list(session.scalars(query))
    return Showcase(username, show_quantity, total, items)


def get_show_quantity(sessions: sessionmaker[Session], user_id: int) -> bool:
    with sessions() as session:
        return bool(session.scalar(select(User.show_quantity).where(User.id == user_id)))


def set_show_quantity(sessions: sessionmaker[Session], user_id: int, value: bool) -> bool:
    with sessions() as session:
        user = session.get(User, user_id)
        user.show_quantity = value
        session.commit()
        return user.show_quantity
