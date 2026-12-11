# Resultado de pruebas funcionales
Fecha: 2026-12-10 · URL: http://localhost:5173 · Navegador: Chromium 159.0.8154.6 · Requerimiento: RF-02 · Modo: completo

45 de 45 casos. Dos ejecuciones completas con el mismo resultado.

| Viewport | Ejecutados | Aprobados | Fallidos | Omitidos |
|----------|------------|-----------|----------|----------|
| 1920x1080 | 122 | 122 | 0 | 0 |
| 375x812 | 122 | 122 | 0 | 0 |

## Defectos
Ninguno.

## Casos sin automatizar
Ninguno.

## Condiciones de la ejecución
- Sin `POST /api/test/reset` (RF-06): la tabla `users` se vació por SQL antes de cada prueba (los ítems se borran en cascada), con autorización del usuario.
- En los rechazos se comprueba además en la base de datos que no se creó ningún ítem (pedido por el usuario).
- De `/uploads` se borran solo los archivos creados por las pruebas.

## Evidencias
`evidencias/rf_02_creaci_n_de_tems_y_subida_de_im_genes/2026-12-10_215554/` y `2026-12-10_215912/`.
