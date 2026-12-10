# miColeccion: aplicación

## Requerimientos terminados

| ID | Requerimiento | Estado | Historias |
|----|---------------|--------|-----------|
| RNF-01 | Arquitectura, infraestructura y calidad | Listo para pruebas | HU-RNF01-01, HU-RNF01-02, HU-RNF01-03 |
| RF-01 | Registro y autenticación de usuarios | Listo para pruebas | HU-RF01-01, HU-RF01-02, HU-RF01-03 |

Los endpoints de soporte para QA (`/api/test/reset`, `/api/test/seed` y `/api/health`) llegan con RF-06. El detalle de la implementación está en [IMPLEMENTACION.md](IMPLEMENTACION.md).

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
| Registro | http://localhost:5173/register |
| Inicio de sesión | http://localhost:5173/login |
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

## Cuenta de usuario

| Endpoint | Cuerpo JSON | Respuestas |
|----------|-------------|------------|
| `POST /api/auth/register` | `username`, `email`, `password` | `201`, `400` (duplicado), `422` |
| `POST /api/auth/login` | `email`, `password` | `200`, `401`, `422` |

```bash
curl -i http://localhost:8000/api/auth/register -H 'Content-Type: application/json' \
  -d '{"username":"ana_01","email":"ana@example.com","password":"Clave123"}'
```

Tras registrarse o iniciar sesión se llega a `/dashboard`, provisional hasta RF-03, con el botón de cierre de sesión. El token (24 horas) se guarda en `localStorage` con la clave `access_token`.

## Pruebas del backend

```bash
docker compose run --rm --build backend pytest
```

Usan el PostgreSQL de Compose con una base aparte (`micoleccion_test`) y una carpeta temporal en lugar de `/uploads`.

## Ayudas para QA

```bash
docker compose cp foto.png backend:/uploads/foto.png   # el archivo debe tener permiso de lectura (chmod 644)
docker compose exec backend ls -l /uploads
docker compose logs backend
docker compose exec db psql -U micoleccion -c 'select id, username, email from users'
docker compose exec db psql -U micoleccion -c 'truncate users restart identity'   # limpiar hasta que exista RF-06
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
