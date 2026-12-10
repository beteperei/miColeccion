# Estado de implementación

| Historia | Estado | Criterios verificados | Notas |
|----------|--------|-----------------------|-------|
| HU-RNF01-01 | Implementada | CA-01 a CA-11 | |
| HU-RNF01-02 | Implementada | CA-01, CA-02, CA-03 | CA-02 se cumple sin endpoints que listar; volver a comprobarlo en RF-06 |
| HU-RNF01-03 | Implementada | CA-01 a CA-05 | |
| HU-RF01-01 | Implementada | CA-01 a CA-23 | |
| HU-RF01-02 | Implementada | CA-01 a CA-18 | |
| HU-RF01-03 | Implementada | CA-01 a CA-04 | |

## Decisiones

| ID | Historia u observación | Decisión | Motivo |
|----|------------------------|----------|--------|
| D-01 | HU-RNF01-01 | El frontend se compila con Vite y lo sirve Nginx, que hace de proxy de `/api` y `/static` | Aprobada por el usuario: parecido a producción y estable en las pruebas |
| D-02 | HU-RNF01-01 | Frontend en TypeScript | Aprobada por el usuario |
| D-03 | HU-RNF01-01, OBS-05 | SQLAlchemy 2.x síncrono con psycopg 3; las tablas se crean con `create_all` al arrancar | Aprobada por el usuario. `create_all` no modifica tablas existentes: un cambio de esquema exige `docker compose down -v` |
| D-04 | HU-RNF01-01 CA-11 | En producción el backend no arranca si `JWT_SECRET` está vacío o es el valor por defecto de desarrollo | Aprobada por el usuario. El valor está repetido en `docker-compose.yml` y `backend/app/config.py` |
| D-05 | HU-RNF01-01 | `GET /api/health` no se implementa aquí | Aprobada por el usuario: pertenece a RF-06, aunque la skill de desarrollo lo mencione en la base |
| D-06 | HU-RNF01-01 CA-05 | Python 3.12, Node 22, React 18, Tailwind 3, versiones exactas fijadas | Aprobada por el usuario |
| D-07 | HU-RNF01-01 | React Router 7 | Las versiones 6.x tienen vulnerabilidades según `npm audit`; la 7 admite React 18 |
| D-08 | HU-RNF01-01 | Las pruebas del backend corren con `docker compose run --rm backend pytest`; la imagen incluye las dependencias de prueba | Aprobada por el usuario |
| D-09 | HU-RNF01-03 CA-05 | El backend copia `placeholder.png` a `/uploads` al arrancar si no existe | Aprobada por el usuario |
| D-10 | HU-RNF01-01, HU-RNF01-03 | Proyecto de Compose `micoleccion`, backend sin privilegios, código copiado en las imágenes y página `/` mínima | Aprobada por el usuario |
| D-11 | HU-RNF01-03 | `/static` se sirve con `StaticFiles` de FastAPI | Es entrega de archivos, no un endpoint de la API: no figura en el documento OpenAPI |
| D-12 | RF-01 | La tabla `users` la crea RF-01, y RF-06 la reutiliza y crea `items` | Aprobada por el usuario para implementar RF-01 antes que RF-06. El texto de RNF-01 y RF-06 aún asigna ambas tablas a RF-06 |
| D-13 | HU-RF01-01 | Contraseñas con `bcrypt`, coste 12 | Aprobada por el usuario |
| D-14 | HU-RF01-01, HU-RF01-02 | JWT con PyJWT; el payload es `user_id`, `username` y `exp` | Aprobada por el usuario |
| D-15 | HU-RF01-01 | Email validado con expresión regular propia: ASCII, hasta 254 caracteres, dominio con al menos un punto, sin puntos dobles ni en los extremos y sin guiones al inicio o final de una etiqueta del dominio | Aprobada por el usuario |
| D-16 | HU-RF01-01, HU-RF01-02 | Los errores `422` no incluyen el campo `input`, en toda la API | Aprobada por el usuario: `input` devolvía la contraseña enviada |
| D-17 | RF-01 | Las pruebas del backend usan la base `<POSTGRES_DB>_test`, que crea `conftest.py` | Aprobada por el usuario: no tocan los datos de la aplicación |
| D-18 | HU-RF01-01, HU-RF01-02 | El frontend usa `fetch` y un módulo propio de sesión | Aprobada por el usuario |

## Pendiente para otros requerimientos

- **RF-02:** Nginx limita por defecto el cuerpo de una petición a 1 MB (`413`). Hay que ajustar `client_max_body_size` en `frontend/nginx.conf` para que las imágenes de hasta 5 MB lleguen al backend.
- **RF-06:** crear el modelo `Item` en `backend/app/models.py` y reutilizar `User` y `hash_password` (`app/auth/security.py`) en el `seed`. Los modelos deben importarse antes de `create_tables`.
- **RF-02 a RF-04:** aún no hay una dependencia que valide el token en el backend; la necesita el primer endpoint protegido.
- **Mantenimiento:** Starlette marca como obsoleto el uso de `httpx` en su `TestClient` (propone `httpx2`). Las pruebas pasan; revisarlo al actualizar dependencias.
