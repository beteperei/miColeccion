"""Hash de contrasenas (bcrypt) y emision de tokens (JWT HS256)."""

from datetime import datetime, timedelta, timezone

import bcrypt
import jwt

BCRYPT_ROUNDS = 12
MAX_PASSWORD_BYTES = 72  # bcrypt no procesa mas
TOKEN_LIFETIME = timedelta(hours=24)

# Hash que se compara cuando el email no existe, para que el login tarde lo mismo.
_DUMMY_HASH = bcrypt.hashpw(b"usuario-inexistente", bcrypt.gensalt(BCRYPT_ROUNDS))


def hash_password(password: str) -> str:
    return bcrypt.hashpw(password.encode(), bcrypt.gensalt(BCRYPT_ROUNDS)).decode()


def verify_password(password: str, password_hash: str | None) -> bool:
    """Compara la contrasena. Nunca trunca: mas de 72 bytes no coincide con nada."""
    encoded = password.encode("utf-8", errors="surrogatepass")
    if len(encoded) > MAX_PASSWORD_BYTES:
        return False
    expected = password_hash.encode() if password_hash else _DUMMY_HASH
    matches = bcrypt.checkpw(encoded, expected)
    return matches and password_hash is not None


def create_access_token(user_id: int, username: str, secret: str) -> str:
    payload = {
        "user_id": user_id,
        "username": username,
        "exp": datetime.now(timezone.utc) + TOKEN_LIFETIME,
    }
    return jwt.encode(payload, secret, algorithm="HS256")


def read_identity(token: str, secret: str) -> tuple[int, str] | None:
    """(`user_id`, `username`) de un token firmado y vigente; None en cualquier otro caso."""
    try:
        payload = jwt.decode(
            token,
            secret,
            algorithms=["HS256"],
            options={"require": ["exp", "user_id", "username"]},
        )
    except jwt.InvalidTokenError:
        return None
    user_id, username = payload["user_id"], payload["username"]
    if type(user_id) is not int or not isinstance(username, str):
        return None
    return user_id, username
