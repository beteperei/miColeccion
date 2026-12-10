# Resultado de pruebas funcionales
Fecha: 2026-12-10 · URL: http://localhost:5173 · Navegador: Chromium 159.0.8154.6 · Requerimiento: RF-01

41 casos. Dos ejecuciones completas con el mismo resultado.

| Viewport | Ejecutados | Aprobados | Fallidos | Omitidos |
|----------|------------|-----------|----------|----------|
| 1920x1080 | 111 | 111 | 0 | 0 |
| 375x812 | 105 | 105 | 0 | 0 |

Los 6 tests de desbordamiento horizontal fijan su propia ventana y se ejecutan una sola vez, en el proyecto de escritorio.

## Defectos
Ninguno.

## Casos sin automatizar
Ninguno.

## Condiciones de la ejecución
- Sin `POST /api/test/reset` (RF-06): la tabla `users` se vació por SQL antes de cada prueba, con autorización del usuario.
- TC-RF01-03-002 (botón Atrás): se visita `/dashboard` por segunda vez antes de cerrar sesión, para que Atrás apunte a una página protegida. Aprobado por el usuario.
