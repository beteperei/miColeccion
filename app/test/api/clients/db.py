"""Acceso a la base de datos de Compose, para comprobar efectos que la API no expone."""

import json
import subprocess
from decimal import Decimal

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


def items() -> list:
    """Filas de `items`, ordenadas por id. Los decimales se leen sin perder la escala."""
    rows = _psql("select coalesce(json_agg(i order by i.id), '[]') from items i")
    return json.loads(rows, parse_float=Decimal)


def _compose(*args) -> str:
    result = subprocess.run(
        ["docker", "compose", "-f", str(config.COMPOSE_FILE), *args],
        capture_output=True, text=True, timeout=180,
    )
    if result.returncode != 0:
        raise RuntimeError(f"docker compose {args[0]} fallo: {result.stderr.strip()}")
    return result.stdout


def uploads() -> set:
    """Nombres de los archivos guardados en /uploads."""
    return set(_compose("exec", "-T", "backend", "ls", "-1A", "/uploads").split())


def delete_uploads(names: set) -> None:
    """Borra solo los archivos indicados (los creados por una prueba)."""
    if not config.IS_LOCAL:
        raise RuntimeError(f"No se borran archivos en un host no local: {config.BASE_URL}")
    names = sorted(names - {"placeholder.png"})
    if names:
        _compose("exec", "-T", "backend", "rm", "-f", "--", *[f"/uploads/{n}" for n in names])


# --- Base temporal, para probar la puesta en marcha sobre un esquema anterior ---

def create_database(name: str) -> None:
    drop_database(name)
    _psql(f'create database "{name}"')


def drop_database(name: str) -> None:
    if not config.IS_LOCAL or not name.endswith("_qa_tmp"):
        raise RuntimeError(f"Solo se elimina una base temporal local: {name}")
    _psql(f'drop database if exists "{name}" with (force)')


def query(database: str, sql: str) -> str:
    return _compose("exec", "-T", "db", "psql", "-U", config.POSTGRES_USER, "-d", database,
                    "-v", "ON_ERROR_STOP=1", "-Atc", sql).strip()


def start_app_once(database: str) -> None:
    """Arranca y detiene la aplicacion en un contenedor aparte, contra otra base."""
    script = ("from fastapi.testclient import TestClient\n"
              "from app.main import create_app\n"
              "with TestClient(create_app()):\n    pass\n")
    _compose("run", "--rm", "-T", "--no-deps", "-e", f"POSTGRES_DB={database}",
             "backend", "python", "-c", script)


def show_quantity(username: str) -> bool:
    """Valor guardado de show_quantity, para comprobar que un rechazo no lo cambió."""
    name = username.replace("'", "''")
    return _psql(f"select show_quantity from users where username = '{name}'") == "t"


# --- Backends temporales con otro ENV (RF-06) ---

def start_backend(name: str, port: int, env: dict, unset: tuple = ()) -> None:
    """Inicia un backend extra de Compose (misma base y /uploads) publicado en `port`."""
    command = "uvicorn app.main:create_app --factory --host 0.0.0.0 --port 8000"
    prefix = "".join(f"unset {var}; " for var in unset)
    args = ["run", "-d", "--no-deps", "--name", name, "-p", f"{port}:8000"]
    for key, value in env.items():
        args += ["-e", f"{key}={value}"]
    _compose(*args, "--entrypoint", "sh", "backend", "-c", f"{prefix}exec {command}")


def stop_backend(name: str) -> None:
    subprocess.run(["docker", "rm", "-f", name], capture_output=True, text=True, timeout=60)


def stop_db() -> None:
    _compose("stop", "db")


def start_db() -> None:
    _compose("start", "db")
