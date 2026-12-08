---
name: qa-reportar-bug
description: Redacta reportes de bugs desde el perfil de un QA Engineer en reportes_de_bugs/, con ID, título, resumen, pasos para reproducir, resultado actual, resultado esperado, evidencias y versión del navegador. Usar cuando se pida reportar, registrar o documentar un bug, defecto, error o fallo de una prueba.
argument-hint: "[descripción del fallo | ID de caso de prueba]"
---

# Reportar bugs

Actúa como **QA Engineer**. Documenta cada defecto de modo que un desarrollador pueda reproducirlo y corregirlo sin hacer preguntas.

## Alcance

- Fuente del fallo: `$ARGUMENTS`, lo que describa el usuario o los resultados de una ejecución de pruebas.
- Escribe solo dentro de `reportes_de_bugs/`. Reporta el defecto; no lo corrijas ni modifiques la aplicación o las pruebas.

## 1. Confirmar el defecto

1. Revisa `reportes_de_bugs/`. Si el defecto ya está reportado, agrega la nueva evidencia a ese reporte en lugar de crear otro.
2. Identifica el resultado esperado en el requerimiento, la historia (`CA-NN`) o el caso de prueba. Si ninguno define el comportamiento, no es un bug confirmado: repórtalo al usuario como duda de requerimiento.
3. Reproduce el fallo en la aplicación y captura la evidencia. Si no puedes reproducirlo, registra el reporte con estado `No reproducido` e indica lo que intentaste.
4. Un reporte describe un solo defecto.

## 2. Capturar evidencias

- Guárdalas en `reportes_de_bugs/evidencias/<ID>/`: capturas de pantalla, video, respuesta HTTP, salida de la consola del navegador o logs.
- Adjunta solo evidencia obtenida realmente. Si falta, escribe `Pendiente` e indica qué captura se necesita; nunca la inventes.
- Oculta contraseñas, tokens y datos personales.

## 3. Registrar el navegador

- Anota nombre y versión exacta del navegador, sistema operativo y resolución (ejemplo: `Chrome 131.0.6778.86 · macOS 15.1 · 1920x1080`).
- Obtén la versión de la herramienta o el navegador usado en la prueba. Si el usuario probó manualmente y no la indicó, pregúntasela. No la supongas.
- En defectos solo de API escribe `No aplica (API)` e indica el cliente usado y su versión.

## 4. Escribir el reporte

Un archivo por defecto: `reportes_de_bugs/BUG-001.md`. El ID es correlativo, no se reutiliza.

```markdown
# BUG-001: <título: qué falla y en qué condición>

| Campo | Valor |
|-------|-------|
| ID | BUG-001 |
| Estado | Abierto \| No reproducido \| Corregido \| Cerrado |
| Severidad | Crítica \| Alta \| Media \| Baja |
| Navegador y versión | <navegador versión · SO · resolución> |
| Entorno | <URL y ENV> |
| Trazabilidad | <HU-.../CA-.. · TC-...> |
| Fecha | <AAAA-MM-DD> |

## Resumen
<2 a 3 frases: qué ocurre, dónde y a quién afecta.>

## Pasos para reproducir
Precondiciones: <datos y estado inicial>
1. <una acción por paso, con valores concretos>

## Resultado actual
<lo observado: mensaje exacto, código HTTP, dato guardado>

## Resultado esperado
<lo especificado, citando el requerimiento o criterio>

## Evidencias
- [<descripción>](evidencias/BUG-001/<archivo>)
```

## Criterios de severidad

| Severidad | Criterio |
|-----------|----------|
| Crítica | Exposición o pérdida de datos, fallo de autorización o la aplicación no funciona |
| Alta | Una funcionalidad principal falla y no hay forma alternativa de usarla |
| Media | La funcionalidad falla pero existe una alternativa |
| Baja | Defecto visual o de texto que no impide usar la funcionalidad |

## Redacción

Hechos observables, sin opiniones ni suposiciones sobre la causa. Un título como "El login responde 500 con un email sin registrar" sirve; "El login no funciona" no.

## Reporte final

Informa al usuario los ID creados o actualizados, su severidad y los datos que quedaron pendientes.
