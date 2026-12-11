# Resumen de casos de API

Los IDs se abrevian: `01-001` es `TC-API-RF01-01-001`.

| Historia | Criterio | Casos |
|----------|----------|-------|
| HU-RF01-01 | CA-01 | 01-001, 01-022 |
| HU-RF01-01 | CA-02 | 01-002 |
| HU-RF01-01 | CA-03 | 01-003 |
| HU-RF01-01 | CA-04 | 01-004 a 01-007 |
| HU-RF01-01 | CA-05 | 01-008, 01-009, 01-023 |
| HU-RF01-01 | CA-06 | 01-010 |
| HU-RF01-01 | CA-07 | 01-011 a 01-013, 01-023 |
| HU-RF01-01 | CA-08 | 01-014 |
| HU-RF01-01 | CA-09 | 01-015, 01-016 |
| HU-RF01-01 | CA-12 | 01-017, 01-024 |
| HU-RF01-01 | CA-13 | 01-005 |
| HU-RF01-01 | CA-14, CA-18 | 01-018, 01-024 |
| HU-RF01-01 | CA-15 | 01-019, 01-020 |
| HU-RF01-01 | CA-22 | 01-021 |
| HU-RF01-01 | CA-24 | 01-025 |
| HU-RF01-02 | CA-01 | 02-001, 02-009 |
| HU-RF01-02 | CA-02 | 02-002 |
| HU-RF01-02 | CA-03 | 02-003, 02-010 |
| HU-RF01-02 | CA-04 | 02-004, 02-011 |
| HU-RF01-02 | CA-09, CA-12 | 02-005 |
| HU-RF01-02 | CA-10 | 02-006 |
| HU-RF01-02 | CA-11 | 02-007 |
| HU-RF01-02 | CA-17 | 02-008 |
| HU-RF01-02 | CA-19 | 02-012 |

## Fuera del nivel de API
- HU-RF01-01: CA-10, CA-11, CA-16, CA-17, CA-19, CA-20, CA-21 y CA-23 son de interfaz.
- HU-RF01-02: CA-05 a CA-08, CA-13 a CA-16 y CA-18 son de interfaz.
- HU-RF01-03: no define endpoint; no tiene casos de API.

## Pendientes
- Token alterado o vencido y acceso a recursos ajenos: RF-01 no tiene endpoints protegidos; corresponde a RF-02 en adelante.

## Definiciones del usuario (aún no registradas en las historias)
- Un campo no especificado en el registro se ignora (01-022).
- La contraseña nunca aparece en una respuesta 422 (01-023, 02-011).
- Tabuladores y saltos de línea en los extremos de username y email se recortan (01-024, 02-005).
