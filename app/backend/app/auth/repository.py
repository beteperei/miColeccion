"""Acceso a datos de usuarios."""

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models import User


def find_by_username(session: Session, username: str) -> User | None:
    return session.scalar(select(User).where(User.username == username))


def find_by_email(session: Session, email: str) -> User | None:
    return session.scalar(select(User).where(User.email == email))
