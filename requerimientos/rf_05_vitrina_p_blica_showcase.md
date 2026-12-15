# RF-05: Vitrina Pública (Showcase)

**Estado:** Listo para pruebas

## 1. Descripción
El sistema debe proveer una vista pública tipo galería accesible mediante URL única por usuario, diseñada para compartir y presumir las piezas seleccionadas sin necesidad de iniciar sesión.

## 2. Reglas de Negocio
* **Acceso Anónimo:** No requiere cabecera `Authorization` ni cuenta registrada para visualizarse.
* **Filtro de Privacidad:** Solo se deben consultar y renderizar los ítems del usuario especificado que tengan `is_public == true`.
* **Ocultamiento Estricto de Costos:** El campo `cost_price` es información confidencial del dueño. **Nunca** debe incluirse en el esquema de respuesta JSON de este endpoint ni renderizarse en el HTML de la vitrina.
* **Cantidad:** El dueño configura con un interruptor (`show_quantity`), que aplica a todos sus ítems, si la cantidad (`quantity`) se muestra en la vitrina. Por defecto es `true`. Con `true`, cada ítem de la vitrina incluye `quantity`; con `false`, se omite la clave. El interruptor está en una sección de `/dashboard`, junto a `btn-view-showcase`, y usa `GET` y `PUT /api/me/showcase-settings` (ver sección 3).
* **Usuarios inactivos:** La vitrina de un usuario inactivo (`is_active = false`) responde igual que la de un usuario inexistente: `404 Not Found`.
* **Paginación:** `page` es un entero desde 1 (por defecto 1) y `limit` un entero de 1 a 100 (por defecto 50). Valores inválidos dan `422` con el formato por defecto de FastAPI; una página fuera de rango da `200` con `items` vacío. `total_public_items` cuenta todos los ítems públicos del usuario.
* **Orden:** `created_at` descendente y, con igual fecha, `id` descendente.
* **Username en la ruta:** se quitan los espacios de los extremos y se ignoran las mayúsculas; un formato inválido (RF-01) da `404`.

## 3. Especificación de API
* **`GET /api/showcase/{username}`** *(Público)*
  * *Query Params opcionales:* `?page=1&limit=50`
  * *Respuestas:*
    * `200 OK`:
      ```json
      {
        "username": "string",
        "total_public_items": 15,
        "items": [
          {
            "id": 1,
            "name": "string",
            "category": "string",
            "description": "string",
            "image_url": "string"
          }
        ]
      }
      ```
    * Con `show_quantity` `true`, cada ítem agrega `quantity`.
    * `404 Not Found`: `{"detail": "Vitrina no encontrada"}` si el `username` no existe, tiene formato inválido o su usuario está inactivo.
    * `422 Unprocessable Entity`: `page` o `limit` inválidos.
* **`GET /api/me/showcase-settings`** *(Requiere `Authorization: Bearer <token>`)*: `200 {"show_quantity": true}`; `401 {"detail": "No autenticado"}`.
* **`PUT /api/me/showcase-settings`** *(Requiere `Authorization: Bearer <token>`)*, JSON `{"show_quantity": true|false}`: `200 {"show_quantity": bool}`, `401 {"detail": "No autenticado"}`, `422` si no es booleano.

## 4. Requisitos de Interfaz y Testabilidad (UI)
* Ruta pública: `/showcase/{username}`.
* Diseño en cuadrícula responsiva (Grid) optimizada para visualizar fotografías.
* Diseño responsivo: `/showcase/{username}` se renderiza sin desbordamientos horizontales ni solapamiento de tarjetas en resoluciones Desktop (`1920x1080`) y Mobile (`375x812`), verificado en Chromium.
* Tarjeta: foto, `name`, `category` y `description` completa (omitida si es `null`) y, si `show_quantity` es `true`, "Cantidad: N". Sin enlace de vuelta ni botón de copiar la URL.
* Paginación: 50 ítems por página; `showcase-prev-page`, `showcase-next-page` y `showcase-pagination-info` ("Página X de Y") solo con 2 o más páginas.
* Estados: "Cargando..."; ante `500` o sin conexión, `showcase-error-msg` muestra "No se pudo completar la solicitud. Inténtalo de nuevo"; `showcase-empty-state` muestra "Este coleccionista aún no tiene ítems públicos"; `showcase-not-found` muestra "Vitrina no encontrada".
* Configuración en `/dashboard`: `showcase-quantity-toggle`, `showcase-settings-msg` ("Configuración guardada") y `showcase-settings-error-msg` ("No se pudo completar la solicitud. Inténtalo de nuevo"); ante `401` se borra el token y se redirige a `/login`.
* Atributos obligatorios:
  * `data-testid="showcase-item-image-{id}"`, `showcase-item-name-{id}`, `showcase-item-category-{id}`, `showcase-item-description-{id}`, `showcase-item-quantity-{id}`
  * `data-testid="showcase-header-username"`
  * `data-testid="showcase-item-card-{id}"`
  * `data-testid="showcase-empty-state"` (cuando el usuario existe pero tiene 0 ítems públicos)
  * `data-testid="showcase-not-found"` (cuando el usuario no existe o está inactivo)

## 5. Rendimiento
* **Latencia API:** `GET /api/showcase/{username}?page=1&limit=100`, para un usuario con 100 ítems públicos con la imagen placeholder (creado con `POST /api/test/seed?username=qa_collector&items=100` de RF-06, que debe implementarse antes de automatizar esta prueba), debe responder en `< 300ms` (percentil 95) con menos del 1% de errores.
* **Perfil de carga:** subida de 30 s hasta 50 usuarios virtuales concurrentes, 2 minutos sostenidos y bajada de 10 s, con 1 s de pausa entre peticiones de cada usuario.
* **Entorno de medición:** equipo local, con la aplicación en Docker y `ENV=test`.
