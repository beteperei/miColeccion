# Resultado de pruebas funcionales
Fecha: 2026-12-10 · URL: http://localhost:5173 · Navegador: Chromium 159.0.8154.6 · Requerimiento: RF-01 · Modo: completo

43 de 43 casos. Dos ejecuciones completas con el mismo resultado.

| Viewport | Ejecutados | Aprobados | Fallidos | Omitidos |
|----------|------------|-----------|----------|----------|
| 1920x1080 | 114 | 114 | 0 | 0 |
| 375x812 | 108 | 108 | 0 | 0 |

Los 6 tests de desbordamiento horizontal fijan su propia ventana y se ejecutan una sola vez, en el proyecto de escritorio.

## Defectos
Ninguno.

## Casos sin automatizar
Ninguno.

## Condiciones de la ejecución
- Sin `POST /api/test/reset` (RF-06): la tabla `users` se vació por SQL antes de cada prueba (los ítems se borran en cascada), con autorización del usuario.
- No hay endpoint para desactivar usuarios: `TC-RF01-01-023` y `TC-RF01-02-016` cambian `is_active` por SQL.

## Evidencias
`evidencias/rf_01_registro_y_autenticaci_n_de_usuarios/2026-12-10_211902/` y `2026-12-10_212100/`.
