"""Rutas /api/auth."""

from fastapi import APIRouter, HTTPException, Request, status

from app.auth import service
from app.auth.schemas import (
    ErrorResponse,
    LoginRequest,
    LoginResponse,
    RegisterRequest,
    RegisterResponse,
)
from app.auth.security import create_access_token

router = APIRouter(prefix="/api/auth", tags=["auth"])


# Funciones sincronas: FastAPI las ejecuta en un pool de hilos y bcrypt no bloquea el servidor.
@router.post(
    "/register",
    status_code=status.HTTP_201_CREATED,
    response_model=RegisterResponse,
    responses={400: {"model": ErrorResponse, "description": "Username o email duplicado"}},
)
def register(data: RegisterRequest, request: Request) -> RegisterResponse:
    try:
        user = service.register_user(
            request.app.state.sessions, data.username, data.email, data.password
        )
    except service.DuplicateUserError as error:
        raise HTTPException(status.HTTP_400_BAD_REQUEST, detail=str(error)) from None
    token = create_access_token(user.id, user.username, request.app.state.settings.jwt_secret)
    return RegisterResponse(
        id=user.id, username=user.username, email=user.email, access_token=token
    )


@router.post(
    "/login",
    response_model=LoginResponse,
    responses={401: {"model": ErrorResponse, "description": "Credenciales incorrectas"}},
)
def login(data: LoginRequest, request: Request) -> LoginResponse:
    try:
        user = service.authenticate(request.app.state.sessions, data.email, data.password)
    except service.InvalidCredentialsError:
        raise HTTPException(
            status.HTTP_401_UNAUTHORIZED,
            detail="Credenciales incorrectas",
            headers={"WWW-Authenticate": "Bearer"},
        ) from None
    token = create_access_token(user.id, user.username, request.app.state.settings.jwt_secret)
    return LoginResponse(access_token=token, username=user.username)
