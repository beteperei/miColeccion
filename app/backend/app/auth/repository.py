"""Acceso a datos de usuarios."""

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models import User


def find_by_username(session: Session, username: str) -> User | None:
    return session.scalar(select(User).where(User.username == username))


def find_by_email(session: Session, email: str) -> User | None:
    return session.scalar(select(User).where(User.email == email))


def find_active(session: Session, user_id: int, username: str) -> User | None:
    """El `username` descarta tokens de un usuario anterior que tenia el mismo id."""
    return session.scalar(
        select(User).where(User.id == user_id, User.username == username, User.is_active)
    )
