# Resultado de pruebas de API
Fecha: 2026-12-10 · URL: http://localhost:8000 · Requerimiento: RF-01 · Modo: completo

Dos ejecuciones completas con el mismo resultado (125 variantes de 37 casos).

| Ejecutados | Aprobados | Fallidos | Omitidos |
|------------|-----------|----------|----------|
| 125 | 125 | 0 | 0 |

## Defectos
Ninguno.

## Casos sin automatizar
Los 37 casos diseñados están automatizados.

## Condiciones de la ejecución
- Sin `POST /api/test/reset` (RF-06): la tabla `users` se vació por SQL antes de cada prueba (los ítems se borran en cascada), con autorización del usuario.
- No hay endpoint para desactivar usuarios: `TC-API-RF01-01-025` y `TC-API-RF01-02-012` cambian `is_active` por SQL.

## Evidencias
`evidencias/rf_01_registro_y_autenticaci_n_de_usuarios/2026-12-10_211551/` y `2026-12-10_211639/`.
