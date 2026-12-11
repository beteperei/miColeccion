"""Acceso a la base de datos de Compose, para comprobar efectos que la API no expone."""

import json
import subprocess

import config


def _psql(sql: str) -> str:
    result = subprocess.run(
        ["docker", "compose", "-f", str(config.COMPOSE_FILE), "exec", "-T", "db",
         "psql", "-U", config.POSTGRES_USER, "-d", config.POSTGRES_DB,
         "-v", "ON_ERROR_STOP=1", "-Atc", sql],
        capture_output=True, text=True, timeout=60,
    )
    if result.returncode != 0:
        raise RuntimeError(f"psql fallo: {result.stderr.strip()}")
    return result.stdout.strip()


def users() -> list:
    """Filas de `users`, ordenadas por id."""
    return json.loads(_psql("select coalesce(json_agg(u order by u.id), '[]') from users u"))


def truncate_users() -> None:
    _psql("truncate table users restart identity cascade")


def deactivate_user(username: str) -> None:
    """Baja logica: no hay endpoint para desactivar usuarios (RF-01 seccion 2)."""
    if not config.IS_LOCAL:
        raise RuntimeError(f"No se modifican datos en un host no local: {config.BASE_URL}")
    name = username.replace("'", "''")
    updated = _psql(f"update users set is_active = false where username = '{name}' returning id")
    if not updated.splitlines()[:1] or not updated.splitlines()[0].isdigit():
        raise RuntimeError(f"No existe el usuario a desactivar: {username}")
