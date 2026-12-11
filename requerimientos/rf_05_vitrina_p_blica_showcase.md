# RF-05: Vitrina Pública (Showcase)

**Estado:** Pendiente

## 1. Descripción
El sistema debe proveer una vista pública tipo galería accesible mediante URL única por usuario, diseñada para compartir y presumir las piezas seleccionadas sin necesidad de iniciar sesión.

## 2. Reglas de Negocio
* **Acceso Anónimo:** No requiere cabecera `Authorization` ni cuenta registrada para visualizarse.
* **Filtro de Privacidad:** Solo se deben consultar y renderizar los ítems del usuario especificado que tengan `is_public == true`.
* **Ocultamiento Estricto de Costos:** El campo `cost_price` es información confidencial del dueño. **Nunca** debe incluirse en el esquema de respuesta JSON de este endpoint ni renderizarse en el HTML de la vitrina.
* **Cantidad:** El dueño configura con un interruptor (`show_quantity`), que aplica a todos sus ítems, si la cantidad (`quantity`) se muestra en la vitrina. Por defecto es `true`. El interruptor está en la configuración al publicar o editar la vitrina (pantalla, endpoint, campo de la respuesta y `data-testid` se definen al refinar este requerimiento).
* **Usuarios inactivos:** La vitrina de un usuario inactivo (`is_active = false`) responde igual que la de un usuario inexistente: `404 Not Found`.
* **Paginación:** Debe soportar paginación mediante parámetros `page` y `limit` para mantener un rendimiento óptimo cuando una vitrina tenga cientos de figuras.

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
    * `404 Not Found`: Si el `username` no existe en la base de datos o su usuario está inactivo.

## 4. Requisitos de Interfaz y Testabilidad (UI)
* Ruta pública: `/showcase/{username}`.
* Diseño en cuadrícula responsiva (Grid) optimizada para visualizar fotografías.
* Diseño responsivo: `/showcase/{username}` se renderiza sin desbordamientos horizontales ni solapamiento de tarjetas en resoluciones Desktop (`1920x1080`) y Mobile (`375x812`), verificado en Chromium.
* Atributos obligatorios:
  * `data-testid="showcase-header-username"`
  * `data-testid="showcase-item-card-{id}"`
  * `data-testid="showcase-empty-state"` (cuando el usuario existe pero tiene 0 ítems públicos)
  * `data-testid="showcase-not-found"` (cuando el usuario no existe o está inactivo)

## 5. Rendimiento
* **Latencia API:** `GET /api/showcase/{username}?page=1&limit=100`, para un usuario con 100 ítems públicos con la imagen placeholder, debe responder en `< 300ms` (percentil 95) con menos del 1% de errores.
* **Perfil de carga:** subida de 30 s hasta 50 usuarios virtuales concurrentes, 2 minutos sostenidos y bajada de 10 s, con 1 s de pausa entre peticiones de cada usuario.
* **Entorno de medición:** equipo local, con la aplicación en Docker y `ENV=test`.
