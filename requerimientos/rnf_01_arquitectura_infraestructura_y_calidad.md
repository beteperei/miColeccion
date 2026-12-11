# RNF-01: Arquitectura, Infraestructura y Estándares de Calidad

**Estado:** Listo para pruebas

## 1. Descripción
Define las restricciones técnicas, de despliegue y testabilidad que debe cumplir la aplicación en su conjunto para servir como laboratorio de pruebas automatizadas.

## 2. Stack Tecnológico Obligatorio
* **Frontend:** React 18+ con Vite, Tailwind CSS y React Router.
* **Backend:** Python 3.11+ con FastAPI, con generación automática de documentación OpenAPI/Swagger en `/docs`. Con `ENV=production`, `/docs` y `/openapi.json` devuelven `404 Not Found`.
* **Base de Datos:** PostgreSQL 15 (requerido para soportar concurrencia real en pruebas de carga).
* **Almacenamiento Estático:** Sistema de archivos local montado en volumen Docker (`/uploads`). La URL `/static/<archivo>` entrega los archivos de `/uploads`, incluido `placeholder.png`; un archivo inexistente devuelve `404 Not Found`.

## 3. Despliegue y Contenedores
* El proyecto debe contener un archivo `docker-compose.yml` en `app/` (raíz de la aplicación) con 3 servicios: `frontend`, `backend` y `db`.
* Toda la aplicación debe iniciarse de forma funcional ejecutando únicamente `docker compose up --build` dentro de `app/`. Se considera iniciada cuando `db` está en estado `healthy`, el frontend responde `200` en `/` y el backend responde `200` en `/docs`; no hay un tiempo máximo de arranque.
* El servicio `backend` debe esperar a que `db` esté saludable (`healthcheck`) antes de ejecutar migraciones/creación de tablas e iniciar el servidor.
* **Puertos publicados:** frontend `5173`, backend `8000` y base de datos `5432`. El frontend redirige (proxy) `/api` y `/static` al backend, sin CORS.
* **Configuración:** `docker-compose.yml` trae valores por defecto solo para desarrollo (`ENV=development`, `JWT_SECRET` y credenciales de la base de datos), reemplazables con un archivo `.env`. Con `ENV=production`, el backend no arranca si `JWT_SECRET` no fue definido.
* **Creación de tablas:** RNF-01 deja el mecanismo de creación de tablas; la tabla `users` la crea RF-01 y la tabla `items` la crea RF-02.
* **Persistencia:** La base de datos y `/uploads` persisten en volúmenes tras `docker compose down`; solo se borran con `docker compose down -v`.

## 4. Rendimiento y Responsividad
Estos requisitos se definen y verifican en el requerimiento que implementa cada pantalla o endpoint:
* **Latencia de la vitrina:** RF-05.
* **Diseño responsivo:** RF-01, RF-03 y RF-05.
