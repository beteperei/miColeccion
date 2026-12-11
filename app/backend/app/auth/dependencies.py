"""Autenticacion de los endpoints protegidos."""

from typing import Annotated

from fastapi import Depends, HTTPException, Request, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from app.auth import repository
from app.auth.security import read_identity
from app.models import User

# auto_error=False: el 401 con su mensaje se responde aqui.
bearer = HTTPBearer(auto_error=False)


def current_user(
    request: Request,
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(bearer)],
) -> User:
    """Usuario activo del token. Responde 401 antes de validar los datos de la peticion."""
    user = None
    if credentials:
        identity = read_identity(credentials.credentials, request.app.state.settings.jwt_secret)
        if identity is not None:
            with request.app.state.sessions() as session:
                user = repository.find_active(session, *identity)
    if user is None:
        raise HTTPException(
            status.HTTP_401_UNAUTHORIZED,
            detail="No autenticado",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return user
