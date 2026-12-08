# RNF-01: Arquitectura, Infraestructura y Estándares de Calidad

**Estado:** Pendiente

## 1. Descripción
Define las restricciones técnicas, de despliegue, rendimiento y testabilidad que debe cumplir la aplicación en su conjunto para servir como laboratorio de pruebas automatizadas.

## 2. Stack Tecnológico Obligatorio
* **Frontend:** React 18+ con Vite, Tailwind CSS y React Router.
* **Backend:** Python 3.11+ con FastAPI (o Node.js con NestJS/Express), con generación automática de documentación OpenAPI/Swagger en `/docs`.
* **Base de Datos:** PostgreSQL 15 (requerido para soportar concurrencia real en pruebas de carga).
* **Almacenamiento Estático:** Sistema de archivos local montado en volumen Docker (`/uploads`).

## 3. Despliegue y Contenedores
* El proyecto debe contener un archivo `docker-compose.yml` en la raíz con 3 servicios: `frontend`, `backend` y `db`.
* Toda la aplicación debe iniciarse de forma funcional ejecutando únicamente `docker compose up --build`.
* El servicio `backend` debe esperar a que `db` esté saludable (`healthcheck`) antes de ejecutar migraciones/creación de tablas e iniciar el servidor.

## 4. Rendimiento y Responsividad
* **Latencia API:** El endpoint `GET /api/showcase/{username}` con 100 ítems paginados debe responder en `< 300ms` (percentil 95) bajo una carga de 50 usuarios virtuales concurrentes.
* **Diseño Responsivo:** La interfaz web debe renderizarse sin desbordamientos horizontales ni solapamiento de tarjetas en resoluciones Desktop (`1920x1080`) y Mobile (`375x812`).