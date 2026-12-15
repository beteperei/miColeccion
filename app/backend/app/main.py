"""Punto de entrada de la API."""

import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.exceptions import RequestValidationError
from fastapi.staticfiles import StaticFiles
from sqlalchemy.orm import sessionmaker

from app.auth.router import router as auth_router
from app.config import Settings, load_settings
from app.database import build_engine, create_tables
from app.errors import validation_error_handler
from app.items.router import router as items_router
from app.showcase.router import router as showcase_router
from app.storage import prepare_uploads
from app.support.router import health_router, test_router

SUPPORT_ENVS = {"development", "test"}

logger = logging.getLogger("uvicorn.error")


def create_app(settings: Settings | None = None) -> FastAPI:
    settings = settings or load_settings()
    engine = build_engine(settings)

    @asynccontextmanager
    async def lifespan(_: FastAPI):
        create_tables(engine)
        logger.info("Creacion de tablas completada")
        prepare_uploads(settings.uploads_dir)
        yield
        engine.dispose()

    app = FastAPI(
        title="miColeccion API",
        lifespan=lifespan,
        docs_url=None if settings.is_production else "/docs",
        openapi_url=None if settings.is_production else "/openapi.json",
        redoc_url=None,
    )
    app.state.settings = settings
    app.state.sessions = sessionmaker(engine, expire_on_commit=False)
    app.add_exception_handler(RequestValidationError, validation_error_handler)
    app.include_router(auth_router)
    app.include_router(items_router)
    app.include_router(showcase_router)
    app.include_router(health_router)
    # Solo existen en development y test; en otro entorno responden el 404 por defecto.
    if settings.env in SUPPORT_ENVS:
        app.include_router(test_router)
    # La carpeta se crea en el arranque (lifespan), por eso check_dir=False.
    app.mount(
        "/static",
        StaticFiles(directory=settings.uploads_dir, check_dir=False),
        name="static",
    )
    return app
