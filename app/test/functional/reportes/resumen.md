# Resultado de pruebas funcionales
Fecha: 2026-12-10 · URL: http://localhost:5173 · Navegador: Chromium 159.0.8154.6 · Requerimiento: RF-01 · Modo: solo ejecutar

41 de 43 casos. Dos ejecuciones completas con el mismo resultado.

| Viewport | Ejecutados | Aprobados | Fallidos | Omitidos |
|----------|------------|-----------|----------|----------|
| 1920x1080 | 111 | 111 | 0 | 0 |
| 375x812 | 105 | 105 | 0 | 0 |

Los 6 tests de desbordamiento horizontal fijan su propia ventana y se ejecutan una sola vez, en el proyecto de escritorio.

## Defectos
Ninguno.

## Casos sin automatizar
- TC-RF01-01-023 (HU-RF01-01/CA-24): username y email de un usuario inactivo siguen reservados. Caso nuevo, sin automatizar.
- TC-RF01-02-016 (HU-RF01-02/CA-19): un usuario inactivo no puede iniciar sesión. Caso nuevo, sin automatizar.

## Condiciones de la ejecución
Sin `POST /api/test/reset` (RF-06): la tabla `users` se vació por SQL antes de cada prueba (los ítems se borran en cascada), con autorización del usuario.
