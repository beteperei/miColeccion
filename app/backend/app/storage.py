"""Almacenamiento de archivos en el sistema de archivos local."""

import shutil
from pathlib import Path

PLACEHOLDER_NAME = "placeholder.png"
PLACEHOLDER_SOURCE = Path(__file__).parent / "assets" / PLACEHOLDER_NAME


def prepare_uploads(uploads_dir: Path) -> None:
    """Asegura que existan la carpeta de archivos y el placeholder."""
    uploads_dir.mkdir(parents=True, exist_ok=True)
    placeholder = uploads_dir / PLACEHOLDER_NAME
    if not placeholder.exists():
        shutil.copyfile(PLACEHOLDER_SOURCE, placeholder)
