"""Reglas de registro e inicio de sesion."""

from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, sessionmaker

from app.auth import repository
from app.auth.security import hash_password, verify_password
from app.models import User


class DuplicateUserError(Exception):
    """El username o el email ya estan registrados. El mensaje es para el usuario."""


class InvalidCredentialsError(Exception):
    pass


def register_user(sessions: sessionmaker[Session], username: str, email: str, password: str) -> User:
    # El hash se calcula antes de abrir la sesion para no retener una conexion mientras tanto.
    user = User(username=username, email=email, password_hash=hash_password(password))
    with sessions() as session:
        _ensure_available(session, username, email)
        session.add(user)
        try:
            session.commit()
        except IntegrityError:
            # Otro registro simultaneo gano entre la comprobacion y el guardado.
            session.rollback()
            _ensure_available(session, username, email)
            raise
        session.refresh(user)
    return user


def authenticate(sessions: sessionmaker[Session], email: str, password: str) -> User:
    with sessions() as session:
        user = repository.find_by_email(session, email)
    # La contrasena se compara tambien si esta inactivo, para que tarde lo mismo.
    if not verify_password(password, user.password_hash if user else None) or not user.is_active:
        raise InvalidCredentialsError
    return user


def _ensure_available(session: Session, username: str, email: str) -> None:
    """Si ambos estan ocupados se informa el del nombre de usuario."""
    if repository.find_by_username(session, username):
        raise DuplicateUserError("El nombre de usuario ya está registrado")
    if repository.find_by_email(session, email):
        raise DuplicateUserError("El email ya está registrado")
