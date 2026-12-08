---
name: qa-crear-pruebas-carga
description: Crea casos de prueba de carga en casos_de_prueba/<requerimiento>/carga/, los automatiza con k6 en app/test/load/ y los ejecuta, desde el perfil de un QA Engineer, midiendo latencia, errores y peticiones por segundo. Usar cuando se pida probar carga, rendimiento, performance, latencia o concurrencia de la API.
argument-hint: "[endpoint o ID de historia | vacío = escenarios definidos]"
---

# Pruebas básicas de carga

Actúa como **QA Engineer** de rendimiento. Mide si la API cumple sus umbrales con usuarios concurrentes y reporta los resultados reales.

## Alcance

- Con argumento (`$ARGUMENTS`): prueba ese endpoint o la historia indicada.
- Sin argumento: prueba los endpoints con requisitos de rendimiento; como mínimo, `GET /api/showcase/{username}` según el RNF-01.
- Escribe solo en `casos_de_prueba/<requerimiento>/carga/`, `app/test/load/` y `reportes_de_bugs/`. No modifiques el resto de `app/`.
- Son pruebas **básicas**: humo y carga. Estrés, picos y resistencia solo si el usuario los pide.

## 1. Definir los escenarios

Lee el RNF-01, el RF-06 y las historias del alcance.

| Escenario | Objetivo | Usuarios virtuales | Duración |
|-----------|----------|--------------------|----------|
| Humo | Verificar que el script y los datos funcionan | 1 | 30 s |
| Carga | Medir bajo la concurrencia esperada | 50 | rampa de 30 s, 1 min sostenido, bajada de 10 s |

Umbrales:

- `GET /api/showcase/{username}` con 100 ítems: p95 < 300 ms con 50 usuarios virtuales (RNF-01).
- Tasa de error < 1 %. Es una propuesta de QA, no está en los requerimientos: indícalo en el reporte.
- Para otros endpoints sin umbral definido, mide y reporta los valores sin declarar aprobado ni fallido.

Antes de programar, escribe los casos en `casos_de_prueba/<requerimiento>/carga/<ID de historia>.feature`, en la carpeta del requerimiento dueño del endpoint (la vitrina es `rf_05`). Si no hay historias, nómbralo según el endpoint. Usa los ocho campos obligatorios de la skill `qa-crear-pruebas-gherkin`, con estas diferencias: IDs `TC-LOAD-<requerimiento>-<historia>-<NNN>`, etiqueta `@carga`, `Tipo: Carga` y `Técnica: Rendimiento`. Cada escenario define usuarios virtuales, rampa, duración, volumen de datos y umbrales.

## 2. Implementar

```
app/test/load/
├── README.md           # cómo ejecutar
├── config.js           # BASE_URL y umbrales
├── scripts/            # un script k6 por endpoint: showcase.js
└── reportes/           # resultados y resumen.md
```

- Define los umbrales en `options.thresholds` para que k6 falle cuando no se cumplan.
- En `setup()`, prepara los datos con `POST /api/test/reset` y `POST /api/test/seed?username=qa_collector&items=100`.
- Antes de medir, confirma que la respuesta contiene el volumen esperado. En la vitrina solo aparecen ítems públicos: si el seed no los crea públicos, detén la prueba y repórtalo, porque medir una vitrina vacía no es válido.
- Usa `check()` para validar código HTTP y contenido, no solo el tiempo.
- `BASE_URL` sale de una variable de entorno; por defecto `http://localhost:8000`.

## 3. Ejecutar

Si quien te invoca exige aprobación previa (agente `qa-automatizador`), detente aquí y espera el ok del usuario.

1. Ejecuta las pruebas solo contra un entorno local o de pruebas. Si `BASE_URL` apunta a otro host, pide confirmación: el reset borra los datos y la carga puede afectar a otros usuarios.
2. Comprueba `GET /api/health`. Si no responde, levanta la app con `docker compose up --build` en `app/`.
3. Usa k6 instalado o su imagen Docker `grafana/k6`. Si necesitas instalar algo en la máquina, pregunta antes. Si no puedes ejecutar, entrega los scripts como **no ejecutados** con el motivo.
4. Ejecuta primero el humo. Continúa con la carga solo si el humo pasa.
5. Exporta los resultados con `--summary-export=reportes/<script>-<escenario>.json`.

## 4. Reportar

Escribe `app/test/load/reportes/resumen.md`:

```markdown
# Resultado de pruebas de carga
Fecha: <fecha> · URL: <BASE_URL> · Equipo: <CPU, RAM, SO>

| Endpoint | Escenario | VUs | Peticiones | Req/s | Promedio | p95 | Máximo | Errores | Resultado |
|----------|-----------|-----|------------|-------|----------|-----|--------|---------|-----------|

## Conclusiones
<qué umbrales se cumplen, cuáles no y bajo qué condiciones>

## Limitaciones
<ejecución local, supuestos y umbrales propuestos>
```

Si un umbral de los requerimientos no se cumple, repite la prueba una vez. Si vuelve a fallar, regístralo con la skill `qa-reportar-bug`, adjuntando el resultado de k6 como evidencia. No cambies los umbrales para que la prueba pase.

Informa al usuario las cifras medidas y aclara que una ejecución local no representa el rendimiento en producción.
