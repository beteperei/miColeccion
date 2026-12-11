"""Modelos de la base de datos."""

from datetime import datetime
from decimal import Decimal

from sqlalchemy import DateTime, ForeignKey, Numeric, String, func, true
from sqlalchemy.orm import Mapped, mapped_column

from app.database import Base


class User(Base):
    """Coleccionista. `username` y `email` se guardan en minusculas, asi que la
    restriccion de unicidad no distingue mayusculas."""

    __tablename__ = "users"

    id: Mapped[int] = mapped_column(primary_key=True)
    username: Mapped[str] = mapped_column(String(30), unique=True)
    email: Mapped[str] = mapped_column(String(254), unique=True)
    password_hash: Mapped[str] = mapped_column(String(60))
    # Borrado logico: un usuario inactivo no puede usar sus tokens.
    is_active: Mapped[bool] = mapped_column(default=True, server_default=true())
    # Se configura en la vitrina (RF-05).
    show_quantity: Mapped[bool] = mapped_column(default=True, server_default=true())


class Item(Base):
    """Objeto de la coleccion de un usuario. `cost_price` es el precio por unidad."""

    __tablename__ = "items"

    id: Mapped[int] = mapped_column(primary_key=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id"), index=True)
    name: Mapped[str] = mapped_column(String(100))
    category: Mapped[str] = mapped_column(String(20))
    description: Mapped[str | None] = mapped_column(String(500))
    cost_price: Mapped[Decimal] = mapped_column(Numeric(10, 2))
    quantity: Mapped[int]
    is_public: Mapped[bool]
    image_url: Mapped[str] = mapped_column(String(255))
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )
