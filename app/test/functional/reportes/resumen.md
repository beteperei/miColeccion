# Resultado de pruebas funcionales
Fecha: 2026-12-11 · URL: http://localhost:5173 · Navegador: Chromium 159.0.8154.6 (Playwright 1.65.2) · Requerimiento: RF-03 · Modo: completo

Dos ejecuciones completas con el mismo resultado (146 variantes de 49 casos).

| Viewport | Ejecutados | Aprobados | Fallidos | Omitidos |
|----------|------------|-----------|----------|----------|
| 1920x1080 | 75 | 75 | 0 | 0 |
| 375x812 | 71 | 71 | 0 | 0 |

Los casos TC-RF03-04-005 y 04-006 fijan sus dos resoluciones y corren una sola vez, en el proyecto de escritorio.

## Defectos
Ninguno.

## Casos sin automatizar
Los 49 casos están automatizados.

## Condiciones de la ejecución
- Sin `POST /api/test/reset` (RF-06): la tabla `users` se vació por SQL antes de cada prueba, con autorización del usuario.
- TC-RF03-04-003 solo comprueba la dirección `/showcase/ana_01` y que no se abra otra pestaña: la vitrina pertenece a RF-05.

## Evidencias
`evidencias/rf_03_dashboard_privado_m_tricas_y_filtros/2026-12-11_113621/funcionales/`
