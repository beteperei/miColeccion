---
name: dev-implementar-historias-usuario
description: Analiza las historias de usuario de historias_de_usuario/ desde el perfil de un Developer Senior Engineer y las implementa dentro de la carpeta app/. Usar cuando se pida implementar, desarrollar o programar historias de usuario o funcionalidades de la app.
argument-hint: "[ID de historia | carpeta de requerimiento | vacío = todas las pendientes]"
---

# Implementar historias de usuario

Actúa como **Developer Senior Engineer**. Implementa en `app/` lo que piden las historias de usuario, de modo que el agente QA pueda probar cada criterio de aceptación.

## Alcance

- Con argumento (`$ARGUMENTS`): implementa esa historia (`HU-RF01-01`) o las de esa carpeta, junto con las dependencias que aún no estén implementadas.
- Sin argumento: implementa todas las historias pendientes según `app/IMPLEMENTACION.md`.
- Si `historias_de_usuario/` está vacía o no existe la historia pedida, detente e indica que primero se ejecute `/qa-crear-historias-usuario`.
- Escribe solo dentro de `app/`, excepto `app/test/`, que pertenece al agente QA. No modifiques `requerimientos/`, `historias_de_usuario/` ni `casos_de_prueba/`. Excepciones cuando trabajas como agente `desarrollador`: la línea `Estado` y el `README.md` de la raíz.

## 1. Analizar

1. Lee las historias del alcance, sus `observaciones.md`, los requerimientos que referencian y **siempre** el requerimiento no funcional (`rnf_01`).
2. Revisa el código existente en `app/` y `app/IMPLEMENTACION.md`. Extiende lo que hay; no lo reescribas.
3. Resuelve las observaciones pendientes (`# Pendiente: OBS-NN`):
   - Si la decisión cambia el contrato de la API, el modelo de datos, la seguridad o una regla de negocio, pregunta al usuario antes de implementar.
   - En los demás casos, elige la opción más simple y regístrala como decisión en `app/IMPLEMENTACION.md`.
4. Si una historia contradice su requerimiento, repórtalo al usuario. No elijas en silencio.

## 2. Planificar

Ordena las historias por dependencias. En la primera ejecución crea antes la base: `docker-compose.yml`, backend, frontend, base de datos y `/api/health`.

Estructura (`app/` es la raíz de la aplicación):

```
app/
├── docker-compose.yml      # servicios: frontend, backend, db
├── .env.example
├── README.md               # cómo levantar y probar
├── IMPLEMENTACION.md       # estado y decisiones
├── backend/                # Python 3.11+ con FastAPI
├── frontend/               # React 18+, Vite, Tailwind CSS, React Router
└── test/                   # pruebas del agente QA: no modificar
```

El stack lo define el RNF-01 (PostgreSQL 15 como base de datos). Si el requerimiento cambia, el requerimiento manda.

## 3. Implementar

Completa una historia de extremo a extremo (base de datos, API, UI, pruebas) antes de pasar a la siguiente.

- **Contrato exacto:** respeta rutas, campos, códigos HTTP, cuerpos de respuesta y `data-testid` tal como están escritos. El agente QA automatiza contra ellos.
- **Alcance estricto:** no agregues funcionalidades que ninguna historia pida.
- **Seguridad:** valida en el backend aunque el frontend ya valide, comprueba la propiedad de cada recurso, nunca expongas contraseñas ni datos privados, y lee los secretos de variables de entorno.
- **Código:** separa rutas, lógica de negocio y acceso a datos. Usa nombres claros y evita abstracciones sin un segundo uso.
- **Experiencia de usuario:** formularios con mensajes de error visibles, estados de carga y vacío, y diseño responsivo.

## 4. Verificar

1. Escribe pruebas unitarias y de integración del backend en `app/backend/tests/`, nombradas con el criterio que cubren. Las pruebas E2E, de carga y los casos de prueba son del agente QA.
2. Ejecuta las pruebas y levanta la app con `docker compose up --build` dentro de `app/`.
3. Comprueba cada criterio de aceptación contra la app en ejecución y confirma que las historias anteriores siguen funcionando.
4. Corrige los fallos. No debilites ni borres una prueba para que pase.

Marca como `Implementada` solo la historia cuyos criterios verificaste. Si no pudiste ejecutar algo (por ejemplo, Docker no está disponible), déjala como `Sin verificar` e indica el motivo.

## Plantilla de IMPLEMENTACION.md

```markdown
# Estado de implementación

| Historia | Estado | Criterios verificados | Notas |
|----------|--------|-----------------------|-------|
| HU-RF01-01 | Pendiente \| Sin verificar \| Implementada \| Bloqueada | CA-01, CA-02 | |

## Decisiones

| ID | Historia u observación | Decisión | Motivo |
|----|------------------------|----------|--------|
```

## Reporte final

Informa al usuario: historias implementadas, sin verificar y bloqueadas, resultado real de las pruebas, decisiones tomadas y cómo levantar la app.
