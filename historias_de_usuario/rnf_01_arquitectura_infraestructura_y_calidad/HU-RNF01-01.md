# HU-RNF01-01: Levantar la aplicación completa con un solo comando

- **Requerimiento:** [RNF-01](../../requerimientos/rnf_01_arquitectura_infraestructura_y_calidad.md)
- **Estado:** Listo para pruebas
- **Prioridad:** Alta
- **Dependencias:** Ninguna

## Historia
Como QA, quiero levantar frontend, backend y base de datos con un solo comando, para tener un laboratorio de pruebas reproducible sin pasos manuales.

## Descripción
El proyecto define los servicios `frontend`, `backend` y `db` en `app/docker-compose.yml` con el stack obligatorio. La tabla `users` la crea RF-01 y la tabla `items` la crea RF-02. La documentación de la API está en HU-RNF01-02, el almacenamiento de archivos en HU-RNF01-03 y `GET /api/health` pertenece a RF-06.

## Criterios de aceptación

```gherkin
# language: es
Característica: Levantar la aplicación completa con un solo comando

  Escenario: CA-01 - Definición de los tres servicios
    Dado el repositorio del proyecto recién clonado
    Cuando se inspecciona el archivo app/docker-compose.yml
    Entonces declara exactamente los servicios "frontend", "backend" y "db"

  Escenario: CA-02 - Arranque desde cero con un solo comando
    Dado un equipo con Docker Compose, sin imágenes, contenedores ni volúmenes previos del proyecto
    Cuando se ejecuta únicamente "docker compose up --build" dentro de app/, sin archivo .env
    Entonces los servicios "frontend", "backend" y "db" quedan en ejecución sin ningún paso manual adicional
    Y "db" está en estado "healthy"
    Y el frontend responde 200 en http://localhost:5173/
    Y el backend responde 200 en http://localhost:8000/docs

  Escenario: CA-03 - El backend espera a que la base de datos esté saludable
    Dado que el servicio "db" tiene un healthcheck definido
    Cuando se ejecuta "docker compose up --build"
    Entonces el backend ejecuta la creación de tablas y arranca el servidor después de que "db" está en estado "healthy"
    Y los registros del backend no muestran errores de conexión a la base de datos

  Escenario: CA-04 - Base de datos que no llega a estar saludable
    Dado que el healthcheck del servicio "db" falla de forma permanente
    Cuando se ejecuta "docker compose up --build"
    Entonces el backend no ejecuta la creación de tablas ni acepta peticiones HTTP

  Esquema del escenario: CA-05 - Versiones del stack obligatorio
    Dado que la aplicación está levantada
    Cuando se inspecciona <componente>
    Entonces <resultado>

    Ejemplos:
      | componente                             | resultado                                               |
      | la versión del servidor del servicio db | es PostgreSQL 15                                        |
      | el intérprete del servicio backend     | es Python 3.11 o superior                               |
      | las dependencias del backend           | incluyen FastAPI                                        |
      | las dependencias del frontend          | incluyen React 18 o superior, Vite, Tailwind CSS y React Router |

  Escenario: CA-06 - Reinicio de la aplicación con datos existentes
    Dado que la aplicación se levantó, contiene datos y se detuvo con "docker compose down"
    Cuando se ejecuta de nuevo "docker compose up --build"
    Entonces el backend arranca sin errores por tablas ya existentes
    Y los datos guardados en la base de datos antes de detenerla siguen presentes

  Escenario: CA-07 - Borrado explícito de los datos
    Dado que la base de datos contiene datos y existe un archivo "foto.png" en /uploads
    Cuando se ejecuta "docker compose down -v" y después "docker compose up --build"
    Entonces los datos anteriores no están en la base de datos
    Y el archivo "foto.png" no está en /uploads

  Escenario: CA-08 - Puerto de la base de datos publicado
    Dado que la aplicación está levantada
    Cuando un cliente de PostgreSQL se conecta a localhost:5432 con las credenciales por defecto
    Entonces la conexión se establece

  Esquema del escenario: CA-09 - El frontend redirige las rutas al backend
    Dado que la aplicación está levantada
    Cuando se solicita GET <ruta> a http://localhost:5173
    Entonces la respuesta tiene el mismo código y cuerpo que la misma ruta en http://localhost:8000

    Ejemplos:
      | ruta                    |
      | /static/placeholder.png |
      | /api/ruta-inexistente   |

  Escenario: CA-10 - Valores por defecto reemplazados con .env
    Dado un archivo app/.env que define JWT_SECRET con el valor "clave-de-prueba"
    Cuando se ejecuta "docker compose up --build"
    Entonces la variable JWT_SECRET del servicio "backend" es "clave-de-prueba"

  Escenario: CA-11 - Producción sin JWT_SECRET definido
    Dado que ENV es "production" y JWT_SECRET no fue definido por quien despliega
    Cuando se ejecuta "docker compose up --build"
    Entonces el backend no arranca ni acepta peticiones HTTP
```

## Interfaz y testabilidad
- **Endpoint:** No aplica
- **Ruta UI:** No aplica
- **data-testid:** No aplica
