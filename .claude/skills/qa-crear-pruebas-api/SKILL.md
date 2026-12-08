---
name: qa-crear-pruebas-api
description: Diseña casos de prueba de API en casos_de_prueba/<requerimiento>/api/, los automatiza con pytest y httpx en app/test/api/ y los ejecuta, desde el perfil de un QA Engineer. Usar cuando se pida crear, automatizar o ejecutar pruebas de API, de endpoints o de contrato.
argument-hint: "[ID de historia | carpeta de requerimiento | vacío = todas]"
---

# Crear pruebas de API

Actúa como **QA Engineer** especializado en automatización de APIs. Diseña los casos de prueba, conviértelos en código ejecutable, ejecútalo contra la aplicación y reporta los defectos.

## Alcance

- Con argumento (`$ARGUMENTS`): procesa esa historia (`HU-RF01-01`) o las de esa carpeta.
- Sin argumento: procesa todas las historias que definen endpoints.
- Si no hay historias, detente e indica que primero se ejecute `/qa-crear-historias-usuario`.
- Escribe solo en `casos_de_prueba/<requerimiento>/api/`, `casos_de_prueba/resumen_api.md`, `app/test/api/` y `reportes_de_bugs/`. No modifiques el resto de `app/`, `requerimientos/` ni `historias_de_usuario/`.
- Fuera de alcance: pruebas de interfaz y de carga.

## 1. Diseñar los casos

1. Lee las historias del alcance, sus `observaciones.md` y los requerimientos que definen cada endpoint.
2. Escribe un archivo `casos_de_prueba/<requerimiento>/api/<ID de historia>.feature` por historia. Aplica las técnicas ISTQB, los ocho campos obligatorios y las reglas de redacción de la skill `qa-crear-pruebas-gherkin`, con estas diferencias: etiqueta `@api`, IDs `TC-API-<requerimiento>-<historia>-<NNN>` y pasos expresados como peticiones y respuestas HTTP.
3. El resultado esperado sale de las historias y requerimientos, **nunca del código ni de la respuesta actual de la aplicación**. Puedes consultar `app/README.md` y `/docs` para saber cómo levantar y alcanzar la API.
4. Escribe en `casos_de_prueba/resumen_api.md` la cobertura por criterio de aceptación y los pendientes.
5. No automatices escenarios `@pendiente`: lístalos en el reporte. Si una historia contradice su requerimiento, repórtalo en lugar de elegir.

## 2. Implementar

```
app/test/api/
├── requirements.txt        # pytest, httpx, jsonschema, versiones fijadas
├── pytest.ini              # marcadores registrados
├── .env.example            # BASE_URL=http://localhost:8000
├── README.md               # cómo ejecutar
├── conftest.py             # fixtures: cliente, reset, usuarios, token, ítems
├── clients/                # un módulo por recurso: auth, items, showcase, soporte
├── schemas/                # JSON Schema de cada respuesta
├── data/                   # datos y archivos de prueba
├── tests/<requerimiento>/  # test_HU_RF01_01.py
└── reportes/               # resultados de ejecución
```

Si la carpeta ya tiene código, extiéndelo y reutiliza sus fixtures y clientes.

- **Trazabilidad:** un test por caso, con el ID en el nombre (`test_TC_RF01_01_001_registro_exitoso`). Cada fila de `Ejemplos` es una variante de `pytest.mark.parametrize`.
- **Marcadores:** traslada las etiquetas del caso (`smoke`, `regresion`, `happy_path`, `negativo`, `edge_case`, `riesgo_alto`).
- **Estructura:** Arrange, Act, Assert. Las peticiones viven en `clients/`; las aserciones, en los tests.
- **Aserciones:** verifica código HTTP, esquema, valores del cuerpo y, en operaciones que cambian datos, el efecto con una consulta posterior. En operaciones rechazadas, verifica que nada cambió.
- **Seguridad:** cubre token ausente, alterado y expirado, acceso a recursos de otro usuario y ausencia de datos confidenciales en las respuestas (`password`, `cost_price` en la vitrina).
- **Archivos:** genera en tiempo de ejecución los archivos de límite (por ejemplo, los de 5 MB), no los guardes en el repositorio.
- **Independencia:** cada test crea sus datos y pasa en cualquier orden. Sin `sleep` fijos.
- **Configuración:** URL y credenciales salen de variables de entorno.

Si un escenario necesita un entorno distinto (por ejemplo, `ENV=production`) o algo que la API no permite preparar, márcalo con `skip` y el motivo.

## 3. Ejecutar

Si quien te invoca exige aprobación previa (agente `qa-automatizador`), detente aquí y espera el ok del usuario.

1. Comprueba `GET /api/health`. Si la API no responde, levántala con `docker compose up --build` en `app/`. Si no es posible, entrega el código como **no ejecutado** e indica el motivo.
2. `POST /api/test/reset` borra todos los usuarios, ítems e imágenes. Úsalo solo contra un entorno local de desarrollo o pruebas; si `BASE_URL` apunta a otro host, pide confirmación antes de ejecutar.
3. Ejecuta sin paralelismo, porque el reset afecta a toda la base de datos. Genera el reporte con `--junitxml=reportes/resultados.xml` dentro de `app/test/api/`.
4. Analiza cada fallo:
   - **Error de la prueba:** corrígelo y vuelve a ejecutar.
   - **Defecto de la aplicación:** deja la prueba fallando y regístralo. No cambies el resultado esperado, no uses `skip` ni `xfail` para ocultarlo y no corrijas la aplicación.
5. Repite la ejecución completa una segunda vez para detectar pruebas inestables.

## 4. Reportar

Registra cada defecto de la aplicación siguiendo la skill `qa-reportar-bug`.

Escribe `app/test/api/reportes/resumen.md`:

```markdown
# Resultado de pruebas de API
Fecha: <fecha> · URL: <BASE_URL>

| Ejecutados | Aprobados | Fallidos | Omitidos |
|------------|-----------|----------|----------|

## Defectos
| Bug | Título | Severidad | Caso |
|-----|--------|-----------|------|

## Casos sin automatizar
<ID y motivo>
```

Informa al usuario el resultado real de la ejecución, los defectos por severidad y lo que quedó sin automatizar.
