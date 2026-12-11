"""Almacenamiento de archivos en el sistema de archivos local."""

import shutil
import uuid
from pathlib import Path

PLACEHOLDER_NAME = "placeholder.png"
PLACEHOLDER_SOURCE = Path(__file__).parent / "assets" / PLACEHOLDER_NAME
PUBLIC_PREFIX = "/static/"
PLACEHOLDER_URL = PUBLIC_PREFIX + PLACEHOLDER_NAME


def prepare_uploads(uploads_dir: Path) -> None:
    """Asegura que existan la carpeta de archivos y el placeholder."""
    uploads_dir.mkdir(parents=True, exist_ok=True)
    placeholder = uploads_dir / PLACEHOLDER_NAME
    if not placeholder.exists():
        shutil.copyfile(PLACEHOLDER_SOURCE, placeholder)


def save_upload(uploads_dir: Path, content: bytes, extension: str) -> str:
    """Guarda el archivo tal como llega, con un nombre unico, y devuelve su URL."""
    name = f"{uuid.uuid4()}.{extension}"
    path = uploads_dir / name
    try:
        path.write_bytes(content)
    except OSError:
        path.unlink(missing_ok=True)
        raise
    return PUBLIC_PREFIX + name


def delete_upload(uploads_dir: Path, url: str) -> None:
    (uploads_dir / url.removeprefix(PUBLIC_PREFIX)).unlink(missing_ok=True)
