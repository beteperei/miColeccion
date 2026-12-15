# Estado de implementación

| Historia | Estado | Criterios verificados | Notas |
|----------|--------|-----------------------|-------|
| HU-RNF01-01 | Implementada | CA-01 a CA-11 | |
| HU-RNF01-02 | Implementada | CA-01, CA-02, CA-03 | CA-02 se cumple sin endpoints que listar; volver a comprobarlo en RF-06 |
| HU-RNF01-03 | Implementada | CA-01 a CA-05 | |
| HU-RF01-01 | Implementada | CA-01 a CA-24 | |
| HU-RF01-02 | Implementada | CA-01 a CA-19 | |
| HU-RF01-03 | Implementada | CA-01 a CA-04 | |
| HU-RF02-01 | Implementada | CA-01 a CA-22 | |
| HU-RF02-02 | Implementada | CA-01 a CA-15 | |
| HU-RF02-03 | Implementada | CA-01 a CA-15 | |
| HU-RF03-01 | Implementada | CA-01 a CA-11 | |
| HU-RF03-02 | Implementada | CA-01 a CA-05 | |
| HU-RF03-03 | Implementada | CA-01 a CA-12 | |
| HU-RF03-04 | Implementada | CA-01 a CA-15 | |
| HU-RF03-05 | Implementada | CA-01 a CA-08 | |
| HU-RF04-01 | Implementada | CA-01 a CA-20 | Pruebas de backend |
| HU-RF04-02 | Implementada | CA-01 a CA-09 | Pruebas de backend |
| HU-RF04-03 | Implementada | CA-01 a CA-15, CA-17 | Playwright (scripts desechables). CA-16: filtros y tamaño comprobados; la página activa se conserva por construcción (se recarga con el mismo estado), sin una prueba con varias páginas |
| HU-RF04-04 | Implementada | CA-01 a CA-09 | Playwright (scripts desechables). CA-10: igual que HU-RF04-03 CA-16 |
| HU-RF06-01 | Implementada | CA-01 a CA-08 | Pruebas de backend |
| HU-RF06-02 | Implementada | CA-01 a CA-14 | Pruebas de backend; 10 000 ítems en 0,3 s contra la app |
| HU-RF06-03 | Implementada | CA-01 a CA-04 | CA-04 comprobado también deteniendo el contenedor `db` |
| HU-RF06-04 | Implementada | CA-01 a CA-07 | CA-02 comprobado también con la app en `ENV=production` |

## Decisiones

| ID | Historia u observación | Decisión | Motivo |
|----|------------------------|----------|--------|
| D-01 | HU-RNF01-01 | El frontend se compila con Vite y lo sirve Nginx, que hace de proxy de `/api` y `/static` | Aprobada por el usuario: parecido a producción y estable en las pruebas |
| D-02 | HU-RNF01-01 | Frontend en TypeScript | Aprobada por el usuario |
| D-03 | HU-RNF01-01, OBS-05 | SQLAlchemy 2.x síncrono con psycopg 3; las tablas se crean con `create_all` al arrancar | Aprobada por el usuario. `create_all` no modifica tablas existentes: un cambio de esquema exige `docker compose down -v` |
| D-04 | HU-RNF01-01 CA-11 | En producción el backend no arranca si `JWT_SECRET` está vacío o es el valor por defecto de desarrollo | Aprobada por el usuario. El valor está repetido en `docker-compose.yml` y `backend/app/config.py` |
| D-05 | HU-RNF01-01 | `GET /api/health` no se implementa aquí | Aprobada por el usuario: pertenece a RF-06, aunque la skill de desarrollo lo mencione en la base |
| D-06 | HU-RNF01-01 CA-05 | Python 3.12, Node 22, React 18, Tailwind 3, versiones exactas fijadas | Aprobada por el usuario |
| D-07 | HU-RNF01-01 | React Router 7 | Las versiones 6.x tienen vulnerabilidades según `npm audit`; la 7 admite React 18 |
| D-08 | HU-RNF01-01 | Las pruebas del backend corren con `docker compose run --rm backend pytest`; la imagen incluye las dependencias de prueba | Aprobada por el usuario |
| D-09 | HU-RNF01-03 CA-05 | El backend copia `placeholder.png` a `/uploads` al arrancar si no existe | Aprobada por el usuario |
| D-10 | HU-RNF01-01, HU-RNF01-03 | Proyecto de Compose `micoleccion`, backend sin privilegios, código copiado en las imágenes y página `/` mínima | Aprobada por el usuario |
| D-11 | HU-RNF01-03 | `/static` se sirve con `StaticFiles` de FastAPI | Es entrega de archivos, no un endpoint de la API: no figura en el documento OpenAPI |
| D-12 | RF-01 | La tabla `users` la crea RF-01, y RF-06 la reutiliza y crea `items` | Aprobada por el usuario para implementar RF-01 antes que RF-06. El texto de RNF-01 y RF-06 aún asigna ambas tablas a RF-06 |
| D-13 | HU-RF01-01 | Contraseñas con `bcrypt`, coste 12 | Aprobada por el usuario |
| D-14 | HU-RF01-01, HU-RF01-02 | JWT con PyJWT; el payload es `user_id`, `username` y `exp` | Aprobada por el usuario |
| D-15 | HU-RF01-01 | Email validado con expresión regular propia: ASCII, hasta 254 caracteres, dominio con al menos un punto, sin puntos dobles ni en los extremos y sin guiones al inicio o final de una etiqueta del dominio | Aprobada por el usuario |
| D-16 | HU-RF01-01, HU-RF01-02 | Los errores `422` no incluyen el campo `input`, en toda la API | Aprobada por el usuario: `input` devolvía la contraseña enviada |
| D-17 | RF-01 | Las pruebas del backend usan la base `<POSTGRES_DB>_test`, que crea `conftest.py` | Aprobada por el usuario: no tocan los datos de la aplicación |
| D-18 | HU-RF01-01, HU-RF01-02 | El frontend usa `fetch` y un módulo propio de sesión | Aprobada por el usuario |
| D-19 | RF-02 | RF-02 se implementa antes que RF-06 y crea la tabla `items` | Decisión del usuario |
| D-20 | RF-02, OBS-28 | `users.show_quantity` (por defecto `true`) se agrega junto con `items` | Decisión del usuario |
| D-21 | HU-RF02-01 | Los usuarios solo se eliminan lógicamente: `users.is_active` (por defecto `true`). Un token de un usuario inactivo recibe `401` | Decisión del usuario |
| D-22 | HU-RF02-02 | Nginx admite hasta 25 MB y el backend rechaza más de 5 MB; por encima de 25 MB responde Nginx `400` con el mismo mensaje | Decisión del usuario |
| D-23 | HU-RF02-01 | `quantity` solo admite dígitos, sin espacios ni signo | Lectura estricta de "entero entre 1 y 9999" |
| D-24 | HU-RF02-01 | `name` y `description` con el carácter nulo reciben `422` | PostgreSQL no puede guardarlo; sin esto la respuesta sería `500` |
| D-25 | HU-RF02-01 | Un campo opcional enviado vacío, incluido `is_public`, cuenta como no enviado | Comportamiento de los formularios en FastAPI |
| D-26 | HU-RF02-02 | Si la extensión y el peso fallan a la vez, se informa el formato | El requerimiento no fija el orden |
| D-27 | HU-RF02-03 | `item-cancel-btn` queda deshabilitado mientras se envía | La solicitud en curso ya no se puede cancelar |
| D-28 | HU-RF02-03 | Precio y cantidad son campos de texto con teclado numérico | `type="number"` envía vacío lo que no entiende y la cantidad se guardaría como 1 |
| D-29 | HU-RF02-02, OBS-36 | El contenido se comprueba decodificando con Pillow; el archivo se guarda sin modificar | Decisión del usuario |
| D-30 | HU-RF02-02 | Un JPEG detectado como MPO se acepta como `.jpg` o `.jpeg` | Indicación del coordinador: fotos de teléfono |
| D-31 | HU-RF02-01, OBS-40 | El token exige que `user_id` y `username` correspondan al mismo usuario activo | Decisión del usuario |
| D-32 | HU-RF01-02, OBS-41 | Un usuario inactivo recibe `401` "Credenciales incorrectas" al iniciar sesión | Decisión del usuario |
| D-33 | HU-RF02-01, OBS-42 | Cada salto de línea de `description` se convierte en `\n` antes de contar y guardar | Decisión del usuario |
| D-34 | HU-RF02-03, OBS-37 | La interfaz descarta al seleccionarlo un archivo con otra extensión o de más de 5 MB | Decisión del usuario |
| D-35 | HU-RF02-02, OBS-43 | Máximo 25 000 000 de píxeles; se comprueba con las medidas de la cabecera, antes de decodificar | Decisión del usuario |
| D-36 | RF-03 | RF-03 se implementa antes que RF-06 | Decisión del usuario. Sus casos funcionales usan `POST /api/test/reset`, que llega con RF-06 |
| D-37 | HU-RF03-01, HU-RF03-03 | Búsqueda y orden con la extensión `unaccent` de PostgreSQL, creada al arrancar | Decisión del usuario. Funciona sobre los datos existentes |
| D-38 | HU-RF03-03 | La búsqueda usa `strpos`, no `LIKE`, y el orden usa la intercalación `C` sobre el nombre normalizado, con `id` como desempate | `unaccent` puede convertir caracteres en `%` o `_`; el orden no depende de la configuración regional de la imagen |
| D-39 | HU-RF03-01 CA-11 | `page` y `limit` solo admiten dígitos; vacío, `1.0`, `+1` o con espacios reciben `422` | Decisión del usuario |
| D-40 | HU-RF03-04, HU-RF03-05 | Al paginar, buscar o filtrar se conservan las tarjetas y métricas anteriores con "Cargando..."; las respuestas atrasadas se cancelan | Decisión del usuario |
| D-41 | HU-RF03-05 | Búsqueda, categoría, página y tamaño viven en el estado del componente, no en la URL | Decisión del usuario: al recargar vuelven los valores por defecto |
| D-42 | HU-RF03-04 CA-03 | `btn-view-showcase` solo navega a `/showcase/{username}`, que queda en blanco hasta RF-05 | Decisión del usuario |
| D-43 | HU-RF03-04 CA-10 | Ante un error se ocultan métricas y tarjetas; los filtros siguen visibles y cambiarlos reintenta | No mostrar datos desfasados junto al error |
| D-44 | HU-RF03-04 | "Anterior" y "Siguiente" se deshabilitan mientras se carga | Evita pedir una página inexistente con dos clics seguidos |
| D-45 | RF-04 | RF-04 se implementa antes que RF-06 | Instrucción del usuario, como con RF-03 |
| D-46 | HU-RF04-01 | El orden de errores se aplica con una dependencia (`owned_item_id`) que corre antes de validar el formulario: 401, 422 del id, 404, 403, 422 del cuerpo y 400 de la imagen | Es el orden de OBS-03; FastAPI valida el cuerpo después de resolver las dependencias |
| D-47 | HU-RF04-01 | El `id` admite de 1 a 2 147 483 647; un valor mayor responde `422` | Un id mayor desbordaría el entero de PostgreSQL y daría `500` |
| D-48 | HU-RF04-01 | PUT lee el formulario crudo para distinguir un campo vacío de uno no enviado: `description` vacía pasa a `null`, `quantity` vacía da `422`; el resto de campos vacíos (incluido `is_public`) cuenta como no enviado | OBS-12 y D-25 |
| D-49 | HU-RF04-01, HU-RF04-02 | Al reemplazar o eliminar, el archivo anterior se borra después de confirmar la base de datos; si la base falla se borra el archivo nuevo. El ítem se bloquea con `SELECT ... FOR UPDATE` durante el cambio | Nunca queda un ítem apuntando a un archivo borrado ni dos solicitudes borrando el mismo archivo |
| D-50 | HU-RF04-03 | El formulario de edición es `ItemModal` con la prop `item`; título "Editar ítem", precio con dos decimales y envía todos los campos (la descripción vacía se envía para vaciarla) | Reutiliza los `data-testid` `item-*` y no duplica el formulario |
| D-51 | HU-RF04-03 | Con cantidad `0` (se ignoran espacios en los extremos) la interfaz abre `confirm-delete-modal` encima del formulario y no envía nada; `00` se envía y recibe `422` "Revisa el campo cantidad" | El requerimiento dice "si se indica 0"; el resto de valores los valida el backend |
| D-52 | HU-RF04-03 | Si el borrado pedido desde la edición falla (404, 403, 500) se cierran ambos modales, se muestra el error en `dashboard-error-msg` y se recarga la lista | Las historias solo definen este caso para el borrado desde la tarjeta (OBS-13); se aplica la misma regla |
| D-53 | HU-RF04-04 | El dashboard retrocede de página con un efecto: si la página mostrada queda vacía y hay resultados, pide la última existente | Cubre eliminar el último ítem de una página y también una página vaciada desde otra sesión |
| D-54 | HU-RF04-03, HU-RF04-04 | Los mensajes `item-success-msg`, `item-error-msg` y `dashboard-error-msg` se limpian al abrir cualquier modal | Evita mensajes de una acción anterior |
| D-55 | RF-05 | RF-05 se implementa antes que RF-06 | Instrucción del usuario, como con RF-03 y RF-04. La carga (HU-RF05-04) y los casos que usen `reset`/`seed` esperan a RF-06 |
| D-56 | HU-RF05-01 | `page` y `limit` se validan como texto de solo dígitos (`limit` de 1 a 100); `1.0`, `+5` o vacío dan `422`. La vitrina no repite `page` ni `limit` en la respuesta | Coherente con D-39 y OBS-04 |
| D-57 | HU-RF05-01 | El `username` de la ruta se normaliza con la misma función de RF-01; si no es válido responde `404` y no `422` | OBS-06 |
| D-58 | HU-RF05-01 | La respuesta usa dos modelos de ítem (con y sin `quantity`) en vez de `exclude_none` | `exclude_none` también quitaría `description: null`, que debe seguir presente |
| D-59 | HU-RF05-01 | Una página fuera de rango no consulta la base (misma guarda que RF-03) | Un `page` enorme desbordaría el OFFSET y daría `500` |
| D-60 | HU-RF05-02 | `PUT /api/me/showcase-settings` usa `StrictBool`: `"si"`, `2`, `null` o `{}` dan `422` | CA-09; pydantic en modo normal aceptaría `"true"` o `1` |
| D-61 | HU-RF05-02 | El interruptor es un checkbox que se deshabilita mientras carga su valor y mientras guarda; ante error vuelve al valor anterior y muestra `showcase-settings-error-msg`; ante `401` borra el token y va a `/login`. Si no se puede leer el valor inicial, muestra el mismo error | CA-11 a CA-13; evita dos cambios simultáneos |
| D-62 | HU-RF05-03 | La vitrina es una ruta pública sin guardas. Muestra como encabezado el `username` devuelto por la API (normalizado), así `/showcase/ANA_01` muestra `ana_01`. En no encontrado o error no hay encabezado | CA-15; no se conoce un username válido si la API no lo confirma |
| D-63 | HU-RF05-03 | La descripción se muestra completa, conservando saltos de línea (`whitespace-pre-line`), y la tarjeta usa `overflow-wrap:anywhere` | OBS-08; evita desbordamientos con textos largos |
| D-64 | HU-RF05-03 | Con `total_public_items` 0 se muestra el estado vacío; la paginación aparece solo con más de 50 ítems públicos. Al cambiar de página se muestra "Cargando..." y se ocultan las tarjetas anteriores | CA-06, CA-10 |
| D-65 | HU-RF05-04 | Verificación básica de rendimiento sin RF-06: 500 peticiones con 50 hilos simultáneos y sin pausa a `?page=1&limit=100` con un usuario de 120 ítems públicos dieron p95 158 ms, máximo 251 ms, 0 errores. No sustituye la prueba k6 | RF-06 aún no existe |

## Pendiente para otros requerimientos

- **QA, pruebas de RF-01:** TC-RF01-01-019 y TC-RF01-02-013 cuentan todas las peticiones a `/api/` tras el doble clic; desde RF-03 el dashboard hace `GET /api/items` al cargar y fallan. Se envía un solo `POST`: los casos deben contar solo ese.
- **RF-06:** reutilizar `User`, `Item` (`backend/app/models.py`) y `hash_password` (`app/auth/security.py`) en el `seed`. El `reset` debe truncar `items` y `users` juntas.
- **RF-05:** implementado. Falta la prueba de carga (HU-RF05-04), que necesita `POST /api/test/seed` de RF-06.
- **RF-06:** los casos de RF-04 que necesiten datos por `POST /api/test/reset` o `/seed` no se pueden ejecutar hasta que llegue RF-06; hasta entonces usar la API de registro y `POST /api/items`.
- **Mantenimiento:** Starlette marca como obsoleto el uso de `httpx` en su `TestClient` (propone `httpx2`). Las pruebas pasan; revisarlo al actualizar dependencias.
| D-53 | RF-06 | RF-06 se implementa después de RF-01 a RF-05; no crea tablas | Instrucción del usuario. Cumple D-12 y D-19 |
| D-54 | HU-RF06-04 | Las rutas `/api/test/*` solo se registran si `ENV` es exactamente `development` o `test`; `/api/health` siempre | Un valor vacío, `staging` o `Production` da el 404 por defecto de FastAPI. En `development`/`test` aparecen en `/docs` |
| D-55 | HU-RF06-01 | `reset` usa `TRUNCATE items, users RESTART IDENTITY CASCADE` y borra los archivos de `/uploads` salvo `placeholder.png` | Los tokens previos dejan de valer porque el usuario ya no existe (401) |
| D-56 | HU-RF06-02 | `seed` guarda usuario e ítems en una transacción con un `INSERT` en lote; `created_at` = hora de la petición + `n` milisegundos | Garantiza `created_at` estrictamente creciente. Un conflicto simultáneo de `username` también da `400` |
| D-57 | HU-RF06-03 | `health` ejecuta `SELECT 1`; cualquier error de conexión da `503` | Cumple OBS-05 |
