"""Acceso a la base de datos y creacion de tablas."""

from sqlalchemy import Engine, create_engine, text
from sqlalchemy.orm import DeclarativeBase

from app.config import Settings


class Base(DeclarativeBase):
    """Base de los modelos. Los modelos deben importarse antes de crear las tablas."""


def build_engine(settings: Settings) -> Engine:
    return create_engine(settings.database_url, pool_pre_ping=True)


def create_tables(engine: Engine) -> None:
    """Crea la extension y las tablas que faltan; los datos existentes no se modifican."""
    with engine.begin() as connection:
        # La busqueda y el orden de los items ignoran las tildes (RF-03).
        connection.execute(text("CREATE EXTENSION IF NOT EXISTS unaccent"))
    Base.metadata.create_all(engine)
