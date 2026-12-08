# miColeccion: aplicación

## Requerimientos terminados

| ID | Requerimiento | Estado | Historias |
|----|---------------|--------|-----------|
| RNF-01 | Arquitectura, infraestructura y calidad | Listo para pruebas | HU-RNF01-01, HU-RNF01-02, HU-RNF01-03 |

Todavía no hay funcionalidades de usuario ni endpoints bajo `/api`: llegan con RF-06 y los siguientes. El detalle de la implementación está en [IMPLEMENTACION.md](IMPLEMENTACION.md).

## Requisitos

- Docker con Docker Compose, en ejecución.
- Puertos `5173`, `8000` y `5432` libres.
- Conexión a internet: para construir las imágenes y para que `/docs` cargue Swagger UI.

## Cómo ejecutar

Todos los comandos se ejecutan dentro de `app/`.

```bash
docker compose up --build        # levantar la aplicación
docker compose down              # detener; conserva la base de datos y /uploads
docker compose down -v           # detener y BORRAR la base de datos y /uploads
```

| Servicio | URL |
|----------|-----|
| Frontend | http://localhost:5173/ |
| Documentación de la API | http://localhost:8000/docs |
| Archivos de `/uploads` | http://localhost:5173/static/placeholder.png |
| PostgreSQL 15 | `localhost:5432`, base, usuario y contraseña `micoleccion` |

## Configuración

Sin archivo `.env` se usan valores solo para desarrollo. Para reemplazarlos, copia `.env.example` como `.env`.

| Variable | Valor por defecto | Notas |
|----------|-------------------|-------|
| `ENV` | `development` | `development`, `test` o `production`. Solo el valor exacto `production` activa el modo producción |
| `JWT_SECRET` | secreto de desarrollo | Con `ENV=production` es obligatorio definir uno propio |
| `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` | `micoleccion` | Se aplican al crear el volumen; para cambiarlas, `docker compose down -v` |

Ejemplo en modo producción, donde `/docs` y `/openapi.json` devuelven `404`:

```bash
ENV=production JWT_SECRET="$(openssl rand -hex 32)" docker compose up --build
```

## Pruebas del backend

```bash
docker compose run --rm --build backend pytest
```

Usan el PostgreSQL de Compose y una carpeta temporal en lugar de `/uploads`.

## Ayudas para QA

```bash
docker compose cp foto.png backend:/uploads/foto.png   # el archivo debe tener permiso de lectura (chmod 644)
docker compose exec backend ls -l /uploads
docker compose logs backend
```

Para comprobar que el backend no arranca con una base de datos que nunca está saludable (HU-RNF01-01, CA-04), crea fuera del repositorio un archivo `db-unhealthy.yml`:

```yaml
services:
  db:
    healthcheck:
      test: ["CMD", "false"]
      interval: 1s
      retries: 3
      start_period: 0s
```

```bash
docker compose -f docker-compose.yml -f /ruta/a/db-unhealthy.yml up --build -d
```
