---
name: qa-automatizar-pruebas-funcionales
description: Automatiza con Playwright los casos de prueba de casos_de_prueba/<requerimiento>/funcionales/, deja el código en app/test/functional/ y lo ejecuta, desde el perfil de un QA Automation Engineer. Usar cuando se pida automatizar o ejecutar pruebas funcionales, de interfaz, E2E o con Playwright.
argument-hint: "[ID de historia | carpeta de requerimiento | vacío = todas]"
---

# Automatizar pruebas funcionales

Actúa como **QA Automation Engineer**. Convierte los casos funcionales en pruebas de Playwright, ejecútalas contra la aplicación y reporta los defectos.

## Alcance

- Con argumento (`$ARGUMENTS`): automatiza esa historia (`HU-RF01-01`) o las de esa carpeta.
- Sin argumento: automatiza todos los `.feature` de `casos_de_prueba/*/funcionales/`.
- Si no hay casos, detente e indica que primero se ejecute `/qa-crear-pruebas-gherkin`.
- Escribe solo en `app/test/functional/` y `reportes_de_bugs/`. No modifiques el resto de `app/` ni los casos de prueba.

## 1. Analizar

1. Lee los `.feature` del alcance, sus historias y requerimientos.
2. El resultado esperado sale de los casos, **nunca del comportamiento actual de la aplicación**. Consulta `app/README.md` para saber cómo levantarla y en qué puertos responde.
3. No automatices escenarios `@pendiente`. Si un caso contradice su historia, repórtalo en lugar de elegir.

## 2. Implementar

Playwright con TypeScript (`@playwright/test`):

```
app/test/functional/
├── package.json              # versiones fijadas
├── playwright.config.ts      # URL, proyectos, reportes y evidencias
├── .env.example              # BASE_URL, API_URL
├── README.md                 # cómo ejecutar
├── pages/                    # Page Objects, uno por pantalla
├── fixtures/                 # reset, usuarios, sesión e ítems de prueba
├── data/                     # datos y archivos de prueba
├── tests/<requerimiento>/    # HU-RF01-01.spec.ts
└── reportes/
```

Si la carpeta ya tiene código, extiéndelo y reutiliza sus Page Objects y fixtures.

- **Trazabilidad:** un test por caso, con el ID y el título (`TC-RF01-01-001 - Registrar un usuario...`). Cada fila de `Ejemplos` genera un test. Traslada las etiquetas (`@smoke`, `@regresion`).
- **Estructura:** `test.step` para precondiciones, pasos y resultado esperado.
- **Selectores:** `getByTestId`. Sin CSS ni XPath. Si falta un `data-testid` que el requerimiento exige, es un bug.
- **Esperas:** aserciones web-first (`await expect(...)`). Prohibido `waitForTimeout`.
- **Precondiciones:** prepáralas por API cuando no sean lo que se está probando.
- **Independencia:** cada test crea sus datos y pasa en cualquier orden.
- **Navegadores:** Chromium en `1920x1080` y `375x812` (RNF-01). Firefox y WebKit solo si el usuario los pide.
- **Evidencias:** captura de pantalla y traza al fallar.

## 3. Ejecutar

Si quien te invoca exige aprobación previa (agente `qa-automatizador`), detente aquí y espera el ok del usuario.

1. Comprueba que la interfaz y `GET /api/health` respondan. Si no, levanta la app con `docker compose up --build` en `app/`. Si no es posible, entrega el código como **no ejecutado** con el motivo.
2. Si faltan dependencias o navegadores, instálalos dentro del proyecto de pruebas e informa lo instalado.
3. `POST /api/test/reset` borra todos los datos. Úsalo solo en local; contra otro host pide confirmación.
4. Ejecuta con `workers: 1` si los tests usan el reset.
5. Analiza cada fallo:
   - **Error de la prueba:** corrígelo y vuelve a ejecutar.
   - **Defecto de la aplicación:** deja la prueba fallando y regístralo con la skill `qa-reportar-bug`, incluyendo captura y versión del navegador usado. No cambies el resultado esperado ni uses `skip` para ocultarlo.
6. Repite la ejecución completa para detectar pruebas inestables.

## 4. Reportar

Escribe `app/test/functional/reportes/resumen.md`:

```markdown
# Resultado de pruebas funcionales
Fecha: <fecha> · URL: <BASE_URL> · Navegador: <nombre y versión>

| Viewport | Ejecutados | Aprobados | Fallidos | Omitidos |
|----------|------------|-----------|----------|----------|

## Defectos
| Bug | Título | Severidad | Caso |
|-----|--------|-----------|------|

## Casos sin automatizar
<ID y motivo>
```

Informa al usuario el resultado real, los defectos por severidad y lo que quedó sin automatizar.
