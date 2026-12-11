"""Archivos de prueba generados en tiempo de ejecucion."""

import io
import os
import struct
import zlib

from PIL import Image

MB = 1024 * 1024
MAX_BYTES = 5 * MB


def encode(fmt: str, size: tuple = (32, 32), mode: str = "RGB", color=(200, 30, 30), **options) -> bytes:
    out = io.BytesIO()
    Image.new(mode, size, color).save(out, fmt, **options)
    return out.getvalue()


def png(total: int = None, color=(200, 30, 30)) -> bytes:
    """PNG valido; con `total`, de ese peso exacto mediante un bloque auxiliar."""
    content = encode("PNG", color=color)
    if total is None:
        return content
    size = total - len(content) - 12
    assert size >= 0
    kind, data = b"qaPd", os.urandom(size)
    chunk = struct.pack(">I", size) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    result = content[:-12] + chunk + content[-12:]  # antes de IEND
    assert len(result) == total
    return result


def jpeg(total: int = None) -> bytes:
    """JPEG valido; con `total`, se rellena con comentarios (COM) tras la marca inicial."""
    content = encode("JPEG")
    if total is None:
        return content
    missing, comments = total - len(content), b""
    while missing:
        size = min(missing, 65537)  # marca (2) + longitud (2) + datos (hasta 65533)
        if 0 < missing - size < 4:
            size -= 4
        comments += b"\xff\xfe" + struct.pack(">H", size - 2) + b"x" * (size - 4)
        missing -= size
    result = content[:2] + comments + content[2:]
    assert len(result) == total
    return result


def webp(total: int = None) -> bytes:
    """WebP valido; con `total`, se agrega un bloque RIFF desconocido."""
    content = encode("WEBP")
    if total is None:
        return content
    size = total - len(content) - 8
    assert size >= 0 and size % 2 == 0
    body = content[8:] + b"qaPd" + struct.pack("<I", size) + b"\0" * size
    result = b"RIFF" + struct.pack("<I", len(body)) + body
    assert len(result) == total
    return result


def jpeg_with_gps() -> bytes:
    exif = Image.Exif()
    exif[0x8825] = {1: "S", 2: (12.0, 2.0, 47.0), 3: "W", 4: (77.0, 1.0, 42.0)}
    content = encode("JPEG", exif=exif.tobytes())
    assert Image.open(io.BytesIO(content)).getexif().get_ifd(0x8825), "sin datos GPS"
    return content


def truncated_png() -> bytes:
    out = io.BytesIO()
    Image.frombytes("RGB", (64, 64), os.urandom(64 * 64 * 3)).save(out, "PNG")
    return out.getvalue()[: len(out.getvalue()) // 2]


def png_of_dimensions(width: int, height: int) -> bytes:
    content = encode("PNG", size=(width, height), mode="L", color=0)
    assert len(content) < MAX_BYTES
    return content
