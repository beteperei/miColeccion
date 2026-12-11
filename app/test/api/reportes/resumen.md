# Resultado de pruebas de API
Fecha: 2026-12-10 · URL: http://localhost:8000 · Requerimiento: RF-01 · Modo: solo ejecutar

Dos ejecuciones completas con el mismo resultado (118 variantes de 35 casos).

| Ejecutados | Aprobados | Fallidos | Omitidos |
|------------|-----------|----------|----------|
| 118 | 118 | 0 | 0 |

## Defectos
Ninguno.

## Casos sin automatizar
Los 35 casos diseñados están automatizados. No hay casos de API diseñados para HU-RF01-01/CA-24 ni HU-RF01-02/CA-19 (usuarios inactivos).

## Condiciones de la ejecución
Sin `POST /api/test/reset` (RF-06): la tabla `users` se vació por SQL antes de cada prueba (los ítems se borran en cascada), con autorización del usuario.
