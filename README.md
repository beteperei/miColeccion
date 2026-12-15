# miColeccion

Aplicación web full-stack para gestionar inventarios de colecciones con vitrina pública, diseñada bajo *Design for Testability* para pruebas de UI, API, carga e IA.

> **Estado del proyecto:** en desarrollo. El registro e inicio de sesión (RF-01) y el registro de ítems con imagen (RF-02) están completados; la base de la aplicación (RNF-01), el dashboard (RF-03) y la edición y eliminación de ítems (RF-04), la vitrina pública (RF-05) y los endpoints de soporte para QA (RF-06) están listos para pruebas.

## Funcionalidades previstas

- **Cuenta de usuario:** registro e inicio de sesión con token JWT.
- **Inventario:** registrar, editar y eliminar objetos, con precio de costo, visibilidad y foto opcional.
- **Dashboard privado:** total de ítems, inversión total, búsqueda por nombre y filtro por categoría.
- **Vitrina pública:** cada usuario comparte sus objetos públicos en `/showcase/{username}`, sin mostrar precios.
- **Soporte para QA:** endpoints para reiniciar y poblar datos en entornos no productivos.

## Requerimientos

| ID | Requerimiento | Estado |
|----|---------------|--------|
| RNF-01 | [Arquitectura, infraestructura y calidad](requerimientos/rnf_01_arquitectura_infraestructura_y_calidad.md) | Listo para pruebas |
| RF-06 | [Endpoints de soporte para automatización QA](requerimientos/rf_06_endpoints_de_soporte_para_automatizaci_n_qa.md) | Listo para pruebas |
| RF-01 | [Registro y autenticación de usuarios](requerimientos/rf_01_registro_y_autenticaci_n_de_usuarios.md) | Completada |
| RF-02 | [Creación de ítems y subida de imágenes](requerimientos/rf_02_creaci_n_de_tems_y_subida_de_im_genes.md) | Completada |
| RF-03 | [Dashboard privado, métricas y filtros](requerimientos/rf_03_dashboard_privado_m_tricas_y_filtros.md) | Listo para pruebas |
| RF-04 | [Edición y eliminación de ítems](requerimientos/rf_04_edici_n_y_eliminaci_n_de_tems.md) | Listo para pruebas |
| RF-05 | [Vitrina pública](requerimientos/rf_05_vitrina_p_blica_showcase.md) | Listo para pruebas |

La tabla sigue el orden de desarrollo: RNF-01 y RF-06 van primero porque las pruebas de los demás dependen de ellos.

## Tecnologías previstas

| Capa | Tecnología |
|------|------------|
| Frontend | React 18+, Vite, Tailwind CSS, React Router |
| Backend | Python 3.11+, FastAPI (documentación en `/docs`) |
| Base de datos | PostgreSQL 15 |
| Infraestructura | Docker Compose |
| Pruebas de API | pytest, httpx |
| Pruebas funcionales | Playwright con TypeScript |
| Pruebas de carga | k6 |

## Metodología

El desarrollo sigue un enfoque **shift left**, un requerimiento a la vez, con tres agentes de Claude Code:

| Paso | Agente | Responsabilidad |
|------|--------|-----------------|
| 1 | [qa-analista](.claude/agents/qa-analista.md) | Crea y refina las historias de usuario y diseña los casos funcionales |
| 2 | [desarrollador](.claude/agents/desarrollador.md) | Implementa las historias |
| 3 | [qa-automatizador](.claude/agents/qa-automatizador.md) | Automatiza y ejecuta pruebas de API, funcionales y de carga, y reporta bugs |

Para ejecutar un paso, pídelo en el chat de Claude Code indicando el requerimiento:

```
usa el agente qa-analista con RNF-01
```

Los agentes preguntan ante cualquier duda, y el `qa-automatizador` pide aprobación antes de ejecutar cada fase de pruebas.

Para correr las pruebas existentes sin crear nuevas, con una única aprobación:

```
usa el agente qa-automatizador con RF-02, solo ejecutar
```

### Estados

`Pendiente` → `En desarrollo` → `Listo para pruebas` → `En pruebas` → `Completada`

Una prueba fallida deja el requerimiento y las historias afectadas en `Bloqueada`. El desarrollador corrige el bug y se repiten las pruebas.

### Skills

| Skill | Función |
|-------|---------|
| `qa-crear-historias-usuario` | Historias de usuario con criterios de aceptación en Gherkin |
| `qa-crear-pruebas-gherkin` | Casos de prueba funcionales con técnicas ISTQB |
| `dev-implementar-historias-usuario` | Implementación de las historias |
| `qa-crear-pruebas-api` | Casos y automatización de API |
| `qa-automatizar-pruebas-funcionales` | Automatización funcional con Playwright |
| `qa-crear-pruebas-carga` | Casos y automatización de carga |
| `qa-reportar-bug` | Reportes de bugs con evidencias |

## Estructura del proyecto

```
.
├── requerimientos/          # requerimientos funcionales y no funcionales
├── historias_de_usuario/    # una carpeta por requerimiento
├── casos_de_prueba/         # <requerimiento>/{funcionales,api,carga}
├── app/                     # aplicación
│   └── test/                # automatización: functional, api, load
├── reportes_de_bugs/        # se crea con el primer bug
├── .claude/                 # agentes y skills
└── CLAUDE.md                # reglas del flujo
```

## Requerimientos terminados

| ID | Resumen |
|----|---------|
| RNF-01 | Frontend, backend y PostgreSQL 15 con `docker compose up --build` dentro de `app/`; documentación en `/docs` y archivos persistentes servidos en `/static`. Listo para pruebas. |
| RF-01 | Registro e inicio de sesión con email y contraseña, token JWT de 24 horas y cierre de sesión (`/register`, `/login`). Completada; el bloqueo de usuarios inactivos, añadido después, está listo para pruebas. |
| RF-02 | Registro de ítems con precio, cantidad, visibilidad y foto opcional, desde `/dashboard` o con `POST /api/items`. Completada. |
| RF-03 | Dashboard en `/dashboard` y `GET /api/items`: métricas, tarjetas de los ítems propios, búsqueda por nombre, filtro por categoría y paginación. Listo para pruebas. |
| RF-04 | Edición de ítems (datos, privacidad y foto) y eliminación con confirmación, desde las tarjetas de `/dashboard` o con `PUT` y `DELETE /api/items/{id}`; solo el propietario puede modificarlos (`403` en otro caso). Listo para pruebas. |
| RF-05 | Vitrina pública en `/showcase/{username}` y `GET /api/showcase/{username}` (sin sesión, solo ítems públicos, sin `cost_price`, paginada), con un interruptor en `/dashboard` para mostrar u ocultar la cantidad (`GET` y `PUT /api/me/showcase-settings`). Listo para pruebas. |
| RF-06 | `POST /api/test/reset`, `POST /api/test/seed` (solo con `ENV` `development` o `test`; `404` en otro caso) y `GET /api/health` (todos los entornos). Listo para pruebas; desbloquea las pruebas de carga de RF-05. |

Cómo ejecutar y probar la aplicación: [app/README.md](app/README.md).
