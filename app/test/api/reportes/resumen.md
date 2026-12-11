# Resultado de pruebas de API
Fecha: 2026-12-10 · URL: http://localhost:8000 · Requerimiento: RF-02 · Modo: completo

Dos ejecuciones completas con el mismo resultado (135 variantes de 46 casos).

| Ejecutados | Aprobados | Fallidos | Omitidos |
|------------|-----------|----------|----------|
| 135 | 135 | 0 | 0 |

## Defectos
Ninguno.

## Casos sin automatizar
Los 46 casos diseñados están automatizados.

## Condiciones de la ejecución
- Sin `POST /api/test/reset` (RF-06): la tabla `users` se vació por SQL antes de cada prueba (los ítems se borran en cascada), con autorización del usuario.
- `TC-API-RF02-01-027` usa una base temporal que se elimina al terminar.
- De `/uploads` se borran solo los archivos creados por las pruebas.

## Evidencias
`evidencias/rf_02_creaci_n_de_tems_y_subida_de_im_genes/2026-12-10_214927/` y `2026-12-10_215046/`.
