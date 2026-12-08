# HU-RNF01-03: Conservar los archivos subidos en un volumen

- **Requerimiento:** [RNF-01](../../requerimientos/rnf_01_arquitectura_infraestructura_y_calidad.md)
- **Estado:** Listo para pruebas
- **Prioridad:** Media
- **Dependencias:** HU-RNF01-01

## Historia
Como coleccionista, quiero que las fotografías de mis objetos se guarden en un volumen persistente, para no perderlas cuando se reconstruyen los contenedores.

## Descripción
El backend usa el sistema de archivos local, en `/uploads`, montado en un volumen Docker. La validación y subida de imágenes pertenece a RF-02 y su borrado por `reset` a RF-06.

## Criterios de aceptación

```gherkin
# language: es
Característica: Conservar los archivos subidos en un volumen

  Escenario: CA-01 - Volumen montado en /uploads
    Dado que la aplicación está levantada
    Cuando se inspeccionan los montajes del servicio "backend"
    Entonces la ruta /uploads corresponde a un volumen Docker
    Y el backend tiene permiso de escritura en /uploads

  Escenario: CA-02 - Archivo conservado tras recrear los contenedores
    Dado que existe un archivo en /uploads
    Cuando se ejecuta "docker compose down" seguido de "docker compose up --build"
    Entonces el archivo sigue en /uploads con el mismo contenido

  Escenario: CA-03 - Acceso HTTP a un archivo guardado
    Dado que existe el archivo "foto.png" en /uploads
    Cuando se solicita GET /static/foto.png
    Entonces la respuesta tiene el código 200 y el contenido del archivo

  Escenario: CA-04 - Acceso HTTP a un archivo inexistente
    Dado que no existe el archivo "no_existe.png" en /uploads
    Cuando se solicita GET /static/no_existe.png
    Entonces la respuesta tiene el código 404

  Escenario: CA-05 - Placeholder disponible tras un arranque desde cero
    Dado que la aplicación se levantó sin volúmenes previos
    Cuando se solicita GET /static/placeholder.png
    Entonces la respuesta tiene el código 200 y el contenido es una imagen PNG
```

## Interfaz y testabilidad
- **Endpoint:** `GET /static/<archivo>`
- **Ruta UI:** No aplica
- **data-testid:** No aplica
