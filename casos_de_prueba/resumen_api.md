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

## RF-02

Los IDs se abrevian: `01-001` es `TC-API-RF02-01-001`.

| Historia | Criterio | Casos |
|----------|----------|-------|
| HU-RF02-01 | CA-01 | 01-001, 01-026 |
| HU-RF02-01 | CA-02 | 01-002 |
| HU-RF02-01 | CA-03 | 01-003, 01-006, 01-028 |
| HU-RF02-01 | CA-04 | 01-007 |
| HU-RF02-01 | CA-05 | 01-008, 01-009 |
| HU-RF02-01 | CA-06 | 01-022, 01-024 |
| HU-RF02-01 | CA-07 | 01-010 |
| HU-RF02-01 | CA-08 | 01-012 |
| HU-RF02-01 | CA-09 | 01-013 |
| HU-RF02-01 | CA-10 | 01-005 |
| HU-RF02-01 | CA-11 | 01-004 |
| HU-RF02-01 | CA-12 | 01-014 |
| HU-RF02-01 | CA-13 | 01-015 |
| HU-RF02-01 | CA-14 | 01-017, 01-018, 01-029 |
| HU-RF02-01 | CA-15 | 01-025 |
| HU-RF02-01 | CA-16 | 01-023 |
| HU-RF02-01 | CA-17 | 01-019, 01-020, 01-030 |
| HU-RF02-01 | CA-18 | 01-021 |
| HU-RF02-01 | CA-19 | 01-020 |
| HU-RF02-01 | CA-20 | 01-011 |
| HU-RF02-01 | CA-21 | 01-027 |
| HU-RF02-01 | CA-22 | 01-016 |
| HU-RF02-02 | CA-01 | 02-001 |
| HU-RF02-02 | CA-02 | 02-002 |
| HU-RF02-02 | CA-03 | 02-003 |
| HU-RF02-02 | CA-04 | 02-004, 02-016 |
| HU-RF02-02 | CA-05 | 02-005 |
| HU-RF02-02 | CA-06 | 02-007 |
| HU-RF02-02 | CA-07 | 02-008 |
| HU-RF02-02 | CA-08 | 02-009 |
| HU-RF02-02 | CA-09 | 02-006 |
| HU-RF02-02 | CA-10 | 02-010 |
| HU-RF02-02 | CA-11 | 02-011 |
| HU-RF02-02 | CA-12 | 02-012 |
| HU-RF02-02 | CA-13 | 02-013 |
| HU-RF02-02 | CA-14 | 02-014 |
| HU-RF02-02 | CA-15 | 02-015 |

### Fuera del nivel de API
- HU-RF02-03: los criterios son de interfaz; no tiene casos de API.

### Pendientes
- Acceso a ítems ajenos por consulta, edición o borrado: no hay endpoints en RF-02; corresponde a RF-03 y RF-04.

### Definiciones del usuario (aún no registradas en el requerimiento)
- `name` con el carácter nulo responde 422 (01-028).
- `is_public` enviado vacío cuenta como omitido y vale false (01-029).
- `quantity` con espacios o signo responde 422 (01-030).
- Un campo adicional como `user_id` se ignora (01-026).
- Con extensión y peso inválidos vale cualquiera de los dos mensajes 400 (02-016).

## RF-03

Los IDs se abrevian: `01-001` es `TC-API-RF03-01-001`.

| Historia | Criterio | Casos |
|----------|----------|-------|
| HU-RF03-01 | CA-01, CA-05 | 01-001 |
| HU-RF03-01 | CA-02 | 01-002, 01-003 |
| HU-RF03-01 | CA-03 | 01-004 |
| HU-RF03-01 | CA-04 | 01-005, 01-006 |
| HU-RF03-01 | CA-06 | 01-007, 01-013 |
| HU-RF03-01 | CA-07 | 01-008 |
| HU-RF03-01 | CA-08 | 01-009 |
| HU-RF03-01 | CA-09 | 01-010, 01-013 |
| HU-RF03-01 | CA-10 | 01-011 |
| HU-RF03-01 | CA-11 | 01-006, 01-012, 01-014 |
| HU-RF03-02 | CA-01 | 02-001, 02-006 |
| HU-RF03-02 | CA-02 | 02-002, 02-006 |
| HU-RF03-02 | CA-03 | 02-003 |
| HU-RF03-02 | CA-04 | 02-004 |
| HU-RF03-02 | CA-05 | 02-005 |
| HU-RF03-03 | CA-01 | 03-001, 03-014 |
| HU-RF03-03 | CA-02 | 03-002, 03-014, 03-015 |
| HU-RF03-03 | CA-03 | 03-003 |
| HU-RF03-03 | CA-04 | 03-004 |
| HU-RF03-03 | CA-05 | 03-005 |
| HU-RF03-03 | CA-06, CA-12 | 03-006 |
| HU-RF03-03 | CA-07 | 03-007 |
| HU-RF03-03 | CA-08 | 03-008 |
| HU-RF03-03 | CA-09 | 03-009 |
| HU-RF03-03 | CA-10 | 03-010, 03-012, 03-013 |
| HU-RF03-03 | CA-11 | 03-011, 03-015 |

### Fuera del nivel de API
- HU-RF03-04 y HU-RF03-05: los criterios son de interfaz; no tienen casos de API.

### Fuera de alcance (decisión del usuario)
- Parámetro repetido (por ejemplo, dos `category`).
- Longitud máxima de `search`.
- Orden entre nombres que difieren en espacios, dígitos o símbolos.

### Definiciones del usuario (aún no registradas en el requerimiento)
- `page=` o `limit=` vacíos responden 422 (01-014).

## RF-04: Edición y eliminación de ítems

Casos en `casos_de_prueba/rf_04_edici_n_y_eliminaci_n_de_tems/api/`. Los escenarios con tabla `Ejemplos` son un solo caso. Todos los CA de HU-RF04-01 (CA-01 a CA-20) y HU-RF04-02 (CA-01 a CA-09) tienen caso.

| Historia | Criterio | Casos |
|----------|----------|-------|
| HU-RF04-01 | CA-01 a CA-20 | 01-001 a 01-020, en el mismo orden (CA-16 = 01-016, CA-15 = 01-015) |
| HU-RF04-01 | CA-04 (placeholder) | 01-021 |
| HU-RF04-02 | CA-01 a CA-09 | 02-001 a 02-009 |
| HU-RF04-02 | CA-07 (placeholder) | 02-010 |

### Fuera del nivel de API
- HU-RF04-03 y HU-RF04-04: criterios de interfaz.

### Pendientes
- Ninguno `@pendiente`. Sin `POST /api/test/reset` (RF-06) los datos se reinician por SQL (`ALLOW_DB_TRUNCATE=1`).

## RF-05: Vitrina pública (Showcase)

Casos en `casos_de_prueba/rf_05_vitrina_p_blica_showcase/api/`. Los escenarios con tabla `Ejemplos` son un solo caso. Todos los CA de HU-RF05-01 (CA-01 a CA-16) y los de API de HU-RF05-02 (CA-01 a CA-09) tienen caso.

| Historia | Criterio | Casos |
|----------|----------|-------|
| HU-RF05-01 | CA-01 a CA-16 | 01-001 a 01-016, en el mismo orden |
| HU-RF05-01 | CA-03 (description null) | 01-017 |
| HU-RF05-02 | CA-01 a CA-09 | 02-001 a 02-010 (CA-07 = 02-007 y 02-008, esta última con tokens alterado, vencido e inactivo) |

### Fuera del nivel de API
- HU-RF05-02 CA-10 a CA-13, HU-RF05-03: interfaz. HU-RF05-04: carga.

### Pendientes
- Ninguno `@pendiente`. Sin `POST /api/test/reset` ni `/seed` (RF-06) los datos se reinician por SQL (`ALLOW_DB_TRUNCATE=1`) y los 120 ítems se crean con `POST /api/items`.

## RF-06: Endpoints de soporte para automatización QA

Casos en `casos_de_prueba/rf_06_endpoints_de_soporte_para_automatizaci_n_qa/api/`. Los escenarios con tabla `Ejemplos` son un solo caso. Todos los CA de las cuatro historias tienen caso.

| Historia | Criterio | Casos |
|----------|----------|-------|
| HU-RF06-01 | CA-01 a CA-08 | 01-001 a 01-008, en el mismo orden |
| HU-RF06-02 | CA-01 a CA-14 | 02-001 a 02-014, en el mismo orden |
| HU-RF06-03 | CA-01 a CA-04 | 03-001 a 03-004, en el mismo orden |
| HU-RF06-04 | CA-01 a CA-07 | 04-001 a 04-007, en el mismo orden |

### Condiciones de ejecución
- Los criterios que requieren otro `ENV` (HU-RF06-03 CA-02, HU-RF06-04 todos) se prueban contra un backend temporal de Compose (`docker compose run`, misma base y `/uploads`), que se elimina al terminar.
- HU-RF06-03 CA-04 detiene el servicio `db` de Compose y lo vuelve a iniciar; no ejecutar en paralelo con otras pruebas.

### Pendientes
- Ninguno `@pendiente`.
