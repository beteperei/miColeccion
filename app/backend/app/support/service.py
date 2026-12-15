"""Reinicio y poblado de datos para pruebas (RF-06)."""

from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import get_args

from sqlalchemy import insert, text
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, sessionmaker

from app.auth import repository
from app.auth.security import hash_password
from app.auth.service import DuplicateUserError
from app.items.schemas import Category
from app.models import Item, User
from app.storage import PLACEHOLDER_NAME, PLACEHOLDER_URL

SEED_PASSWORD = "TestPassword123!"
SEED_COST_PRICE = "10.00"
CATEGORIES = get_args(Category)


def reset_data(sessions: sessionmaker[Session], uploads_dir: Path) -> None:
    """Vacia `items` y `users` reiniciando los IDs, y borra los archivos subidos."""
    with sessions() as session:
        session.execute(text("TRUNCATE TABLE items, users RESTART IDENTITY CASCADE"))
        session.commit()
    for path in uploads_dir.iterdir():
        if path.name != PLACEHOLDER_NAME and path.is_file():
            path.unlink(missing_ok=True)


def seed_data(sessions: sessionmaker[Session], username: str, items: int) -> User:
    """Crea el usuario y sus ítems públicos en una sola transacción (bulk insert)."""
    # El hash se calcula antes de abrir la sesion para no retener una conexion mientras tanto.
    user = User(
        username=username,
        email=f"{username}@example.com",
        password_hash=hash_password(SEED_PASSWORD),
        is_active=True,
        show_quantity=True,
    )
    with sessions() as session:
        if repository.find_by_username(session, username):
            raise DuplicateUserError("El nombre de usuario ya está registrado")
        session.add(user)
        try:
            session.flush()
            if items:
                start = datetime.now(timezone.utc)
                session.execute(
                    insert(Item),
                    [
                        {
                            "user_id": user.id,
                            "name": f"Item {number}",
                            "category": CATEGORIES[(number - 1) % len(CATEGORIES)],
                            "description": None,
                            "cost_price": SEED_COST_PRICE,
                            "quantity": 1,
                            "is_public": True,
                            "image_url": PLACEHOLDER_URL,
                            "created_at": start + timedelta(milliseconds=number),
                        }
                        for number in range(1, items + 1)
                    ],
                )
            session.commit()
        except IntegrityError:
            # Otro poblado simultaneo con el mismo username gano.
            session.rollback()
            raise DuplicateUserError("El nombre de usuario ya está registrado") from None
    return user
