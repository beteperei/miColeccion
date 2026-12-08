# HU-RNF01-02: Consultar la documentación de la API

- **Requerimiento:** [RNF-01](../../requerimientos/rnf_01_arquitectura_infraestructura_y_calidad.md)
- **Estado:** Listo para pruebas
- **Prioridad:** Media
- **Dependencias:** HU-RNF01-01

## Historia
Como QA, quiero consultar la documentación OpenAPI generada por el backend, para diseñar y automatizar las pruebas de API contra el contrato publicado.

## Descripción
El backend genera la documentación OpenAPI a partir de sus endpoints y la publica con Swagger UI en `/docs`, salvo con `ENV=production`. El comportamiento de cada endpoint pertenece a su requerimiento funcional.

## Criterios de aceptación

```gherkin
# language: es
Característica: Consultar la documentación de la API

  Escenario: CA-01 - Swagger disponible en /docs
    Dado que la aplicación está levantada
    Cuando se solicita GET /docs al backend
    Entonces la respuesta tiene el código 200
    Y la página muestra Swagger UI con el documento OpenAPI de la API

  Escenario: CA-02 - La documentación se genera a partir de los endpoints
    Dado que la aplicación está levantada
    Cuando se consulta el documento OpenAPI que carga /docs
    Entonces cada endpoint implementado en el backend aparece con su método y su ruta

  Esquema del escenario: CA-03 - Documentación oculta en producción
    Dado que la aplicación está levantada con ENV igual a "production" y JWT_SECRET definido
    Cuando se solicita GET <ruta> al backend
    Entonces la respuesta tiene el código 404

    Ejemplos:
      | ruta          |
      | /docs         |
      | /openapi.json |
```

## Interfaz y testabilidad
- **Endpoint:** `GET /docs`, `GET /openapi.json` (puerto `8000`)
- **Ruta UI:** No aplica
- **data-testid:** No aplica
