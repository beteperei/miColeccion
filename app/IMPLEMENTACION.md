# Estado de implementación

| Historia | Estado | Criterios verificados | Notas |
|----------|--------|-----------------------|-------|
| HU-RNF01-01 | Implementada | CA-01 a CA-11 | |
| HU-RNF01-02 | Implementada | CA-01, CA-02, CA-03 | CA-02 se cumple sin endpoints que listar; volver a comprobarlo en RF-06 |
| HU-RNF01-03 | Implementada | CA-01 a CA-05 | |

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

## Pendiente para otros requerimientos

- **RF-02:** Nginx limita por defecto el cuerpo de una petición a 1 MB (`413`). Hay que ajustar `client_max_body_size` en `frontend/nginx.conf` para que las imágenes de hasta 5 MB lleguen al backend.
- **RF-06:** los modelos deben importarse antes de `create_tables` para que sus tablas se creen.
- **Mantenimiento:** Starlette marca como obsoleto el uso de `httpx` en su `TestClient` (propone `httpx2`). Las pruebas pasan; revisarlo al actualizar dependencias.
