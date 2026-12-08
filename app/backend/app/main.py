"""Punto de entrada de la API."""

import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles

from app.config import Settings, load_settings
from app.database import build_engine, create_tables
from app.storage import prepare_uploads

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
    # La carpeta se crea en el arranque (lifespan), por eso check_dir=False.
    app.mount(
        "/static",
        StaticFiles(directory=settings.uploads_dir, check_dir=False),
        name="static",
    )
    return app
