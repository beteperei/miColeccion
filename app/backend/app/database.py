"""Acceso a la base de datos y creacion de tablas."""

from sqlalchemy import Engine, create_engine
from sqlalchemy.orm import DeclarativeBase

from app.config import Settings


class Base(DeclarativeBase):
    """Base de los modelos. Los modelos deben importarse antes de crear las tablas."""


def build_engine(settings: Settings) -> Engine:
    return create_engine(settings.database_url, pool_pre_ping=True)


def create_tables(engine: Engine) -> None:
    """Crea las tablas que faltan; las existentes y sus datos no se modifican."""
    Base.metadata.create_all(engine)
