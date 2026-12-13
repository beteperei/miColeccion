# Resultado de pruebas de API
Fecha: 2026-12-11 · URL: http://localhost:8000 · Requerimiento: RF-03 · Modo: completo

Dos pasadas completas con el mismo resultado (90 variantes de 35 casos).

| Ejecutados | Aprobados | Fallidos | Omitidos |
|------------|-----------|----------|----------|
| 90 | 90 | 0 | 0 |

## Defectos
Ninguno.

## Casos sin automatizar
Los 35 casos diseñados están automatizados.

## Condiciones de la ejecución
- Sin `POST /api/test/reset` (RF-06): la tabla `users` se vació por SQL antes de cada prueba (los ítems se borran en cascada), con autorización del usuario.
- La primera ejecución (`2026-12-11_104931`) tuvo 4 variantes fallidas de TC-API-RF03-03-006 por un error de la prueba: la aserción tomaba el último elemento de `loc`, que con los tipos unión es el nombre del tipo y no `category`. Se corrigió la prueba.

## Evidencias
`evidencias/rf_03_dashboard_privado_m_tricas_y_filtros/2026-12-11_104931/` (fallida por error de la prueba) y `2026-12-11_105044/`.
