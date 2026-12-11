"""Comprobacion del contenido de las imagenes."""

import io

from PIL import Image

# Formatos reales que Pillow puede informar para cada extension. Algunos JPEG de telefono
# (varias imagenes en un archivo) se detectan como MPO.
_JPEG = {"JPEG", "MPO"}
FORMATS_BY_EXTENSION = {"jpg": _JPEG, "jpeg": _JPEG, "png": {"PNG"}, "webp": {"WEBP"}}
MAX_PIXELS = 25_000_000  # ancho x alto


def is_valid_image(content: bytes, extension: str) -> bool:
    """Decodifica la imagen, sin modificarla, y comprueba que coincida con la extension."""
    try:
        # `formats` evita ejecutar decodificadores de formatos no permitidos.
        with Image.open(io.BytesIO(content), formats=("JPEG", "PNG", "WEBP")) as image:
            # El tamano se lee de la cabecera: se rechaza antes de reservar memoria.
            if image.width * image.height > MAX_PIXELS:
                return False
            image.load()
            return image.format in FORMATS_BY_EXTENSION[extension]
    except Exception:
        # Un archivo danado o malicioso puede provocar errores de muy distinto tipo.
        return False
