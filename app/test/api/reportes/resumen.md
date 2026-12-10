# Resultado de pruebas de API
Fecha: 2026-12-10 · URL: http://localhost:8000 · Requerimiento: RF-01

Dos ejecuciones completas con el mismo resultado (118 variantes de 35 casos).

| Ejecutados | Aprobados | Fallidos | Omitidos |
|------------|-----------|----------|----------|
| 118 | 118 | 0 | 0 |

## Defectos
Ninguno.

## Casos sin automatizar
Ninguno. HU-RF01-03 no define endpoint. El token alterado o vencido y el acceso a recursos ajenos se probarán cuando existan endpoints protegidos (RF-02 en adelante).

## Condiciones de la ejecución
Sin `POST /api/test/reset` (RF-06): la tabla `users` se vació por SQL antes de cada prueba, con autorización del usuario.
