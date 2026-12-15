# miColeccion: aplicación

## Requerimientos terminados

| ID | Requerimiento | Estado | Historias |
|----|---------------|--------|-----------|
| RNF-01 | Arquitectura, infraestructura y calidad | Listo para pruebas | HU-RNF01-01, HU-RNF01-02, HU-RNF01-03 |
| RF-01 | Registro y autenticación de usuarios | Completada (CA-24 y CA-19 nuevos: listos para pruebas) | HU-RF01-01, HU-RF01-02, HU-RF01-03 |
| RF-02 | Creación de ítems y subida de imágenes | Completada | HU-RF02-01, HU-RF02-02, HU-RF02-03 |
| RF-03 | Dashboard privado, métricas y filtros | Listo para pruebas | HU-RF03-01 a HU-RF03-05 |
| RF-04 | Edición y eliminación de ítems | Listo para pruebas | HU-RF04-01 a HU-RF04-04 |
| RF-05 | Vitrina pública (Showcase) | Listo para pruebas | HU-RF05-01 a HU-RF05-04 |
| RF-06 | Endpoints de soporte para automatización QA | Listo para pruebas | HU-RF06-01 a HU-RF06-04 |

Los endpoints de soporte para QA están descritos en la sección «Endpoints de soporte para QA». El detalle de la implementación está en [IMPLEMENTACION.md](IMPLEMENTACION.md).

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

Tras registrarse o iniciar sesión se llega a `/dashboard`. El token (24 horas) se guarda en `localStorage` con la clave `access_token`.

Si la base de datos se creó antes de RF-02, hay que añadir dos columnas a `users` (o recrear los volúmenes con `docker compose down -v`, que borra los datos):

```bash
docker compose exec db psql -U micoleccion -c 'alter table users add column if not exists is_active boolean not null default true, add column if not exists show_quantity boolean not null default true'
```

Un usuario se desactiva solo desde la base de datos; no puede iniciar sesión ni usar sus tokens:

```bash
docker compose exec db psql -U micoleccion -c "update users set is_active=false where username='ana_01'"
```

## Ítems

Desde `/dashboard`, "Agregar ítem" abre el formulario. Por API:

| Endpoint | Cuerpo `multipart/form-data` | Respuestas |
|----------|------------------------------|------------|
| `POST /api/items` (con `Authorization: Bearer <token>`) | `name`, `category`, `cost_price`; opcionales `description`, `quantity`, `is_public`, `image` | `201`, `400` (imagen), `401`, `422` |

```bash
curl -i http://localhost:8000/api/items -H "Authorization: Bearer $TOKEN" \
  -F name="Goku SSJ" -F category=Figuras -F cost_price=45.50 -F image=@foto.png
```

- `category`: `Figuras`, `Cómics`, `Cartas`, `Videojuegos` u `Otros`.
- `image`: JPG, PNG o WebP válido, de hasta 5 MB y 25 000 000 de píxeles. Se sirve en `/static/<uuid>.<ext>`.

## Dashboard e inventario

`/dashboard` muestra el total de piezas, la inversión total y las tarjetas de los ítems propios, con búsqueda por nombre, filtro por categoría y páginas de 5, 10, 25 o 50. "Ver mi vitrina" lleva a `/showcase/{username}` (ver Vitrina pública).

| Endpoint | Parámetros opcionales | Respuestas |
|----------|-----------------------|------------|
| `GET /api/items` (con `Authorization: Bearer <token>`) | `search`, `category`, `page` (1), `limit` (5, 10, 25 o 50; 10) | `200`, `401`, `422` |

```bash
curl "http://localhost:8000/api/items?search=goku&category=Figuras&page=1&limit=10" -H "Authorization: Bearer $TOKEN"
```

La búsqueda ignora mayúsculas y tildes, y las métricas se calculan sobre todo el inventario. El backend crea al arrancar la extensión `unaccent` de PostgreSQL; no hace falta recrear los volúmenes.

## Edición y eliminación

Cada tarjeta de `/dashboard` tiene "Editar" (`btn-edit-item-{id}`) y "Eliminar" (`btn-delete-item-{id}`). Editar abre el formulario con los datos actuales; si la cantidad se deja en 0, al guardar se pide confirmar el borrado. Eliminar siempre pide confirmación en un modal (`confirm-delete-modal`).

| Endpoint (con `Authorization: Bearer <token>`) | Cuerpo | Respuestas |
|-----------------------------------------------|--------|------------|
| `PUT /api/items/{id}` | `multipart/form-data` parcial: los campos de `POST` son todos opcionales y lo no enviado se conserva | `200`, `400` (imagen), `401`, `403`, `404`, `422` |
| `DELETE /api/items/{id}` | Sin cuerpo | `204`, `401`, `403`, `404`, `422` |

```bash
curl -X PUT http://localhost:8000/api/items/7 -H "Authorization: Bearer $TOKEN" -F quantity=3 -F is_public=true
curl -X DELETE http://localhost:8000/api/items/7 -H "Authorization: Bearer $TOKEN" -i
```

Sin `image` se conserva la foto anterior (no se puede volver al placeholder). Al reemplazar o eliminar, el archivo anterior se borra de `/uploads`, salvo el placeholder. `quantity` 0 en PUT responde `422`.

## Vitrina pública

`/showcase/{username}` se abre sin sesión y muestra en cuadrícula los ítems con `is_public = true` (foto, nombre, categoría, descripción y, si el dueño lo permite, "Cantidad: N"), de 50 en 50, con "Anterior" y "Siguiente" si hay 2 o más páginas. No muestra `cost_price`. Un usuario inexistente o inactivo muestra "Vitrina no encontrada". En `/dashboard`, junto a "Ver mi vitrina", un interruptor (`showcase-quantity-toggle`) decide si la vitrina muestra la cantidad (por defecto sí).

| Endpoint | Parámetros / cuerpo | Respuestas |
|----------|---------------------|------------|
| `GET /api/showcase/{username}` (público) | `page` (1), `limit` (1 a 100; 50) | `200`, `404` `{"detail": "Vitrina no encontrada"}`, `422` |
| `GET /api/me/showcase-settings` (con `Authorization`) | | `200 {"show_quantity": true}`, `401` |
| `PUT /api/me/showcase-settings` (con `Authorization`) | JSON `{"show_quantity": true\|false}` | `200`, `401`, `422` |

```bash
curl "http://localhost:8000/api/showcase/ana_01?page=1&limit=50"
curl -X PUT http://localhost:8000/api/me/showcase-settings -H "Authorization: Bearer $TOKEN" \
  -H 'Content-Type: application/json' -d '{"show_quantity": false}'
```

Orden: más reciente primero (desempate por `id` descendente). El `username` de la ruta ignora mayúsculas y espacios de los extremos; un formato inválido da `404`. No hace falta migrar la base: `show_quantity` ya existe desde RF-02.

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
docker compose exec db psql -U micoleccion -c 'truncate users restart identity cascade'   # borra usuarios e ítems, hasta que exista RF-06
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

## Endpoints de soporte para QA (RF-06)

| Endpoint | Entornos | Respuestas |
|----------|----------|------------|
| `POST /api/test/reset` | solo `ENV=development` o `test` | `200 {"status": "reset_complete"}`. Borra todos los usuarios e ítems, reinicia los IDs y elimina los archivos de `/uploads` salvo `placeholder.png` |
| `POST /api/test/seed?username=qa_collector&items=100` | solo `ENV=development` o `test` | `201` con `username`, `email` (`<username>@example.com`), `password` (`TestPassword123!`) e `items_created`; `400` si el usuario existe; `422` si `username` o `items` (0 a 10000) son inválidos |
| `GET /api/health` | todos | `200 {"status": "ok", "database": "connected"}` o `503 {"status": "error", "database": "disconnected"}` |

No requieren token. Con cualquier otro valor de `ENV` (por ejemplo `production` o `staging`), `reset` y `seed` responden `404 {"detail": "Not Found"}`.

```bash
curl -X POST http://localhost:5173/api/test/reset
curl -X POST "http://localhost:5173/api/test/seed?username=qa_collector&items=100"
curl http://localhost:5173/api/health
```
