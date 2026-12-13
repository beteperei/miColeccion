# RF-03: Dashboard Privado, Métricas y Filtros

**Estado:** Completada

## 1. Descripción
El panel privado del coleccionista debe listar todos sus ítems registrados (públicos y privados), mostrar métricas financieras calculadas y permitir filtrar y buscar objetos de forma ágil.

## 2. Reglas de Negocio
* **Aislamiento de Datos:** Un usuario solo puede visualizar en su dashboard los ítems asociados a su propio `user_id`.
* **Cálculo de Métricas:**
  * *Total de Ítems:* Total de piezas en el inventario del usuario: suma de `quantity` de todos sus ítems ($\sum \text{quantity}$).
  * *Inversión Total:* Suma aritmética exacta de `cost_price` (precio por unidad) multiplicado por `quantity` de todos sus ítems ($\sum \text{cost\_price} \times \text{quantity}$).
* **Filtrado y Búsqueda:** El sistema debe soportar filtrado por coincidencia exacta de `category` y búsqueda parcial (insensible a mayúsculas/minúsculas) por `name`.
  * Las métricas se calculan siempre sobre todo el inventario del usuario; la búsqueda, el filtro y la paginación no las cambian.
* **Búsqueda:** `search` ignora mayúsculas y tildes (`goku` encuentra `Gokú`; la `ñ` equivale a `n`). Se quitan los espacios de los extremos; vacío equivale a no buscar. Todos los caracteres, incluidos `%` y `_`, se buscan como texto. Se combina con `category`.
* **Categoría:** `category` admite los cinco valores exactos de RF-02; vacío equivale a no filtrar y cualquier otro valor es inválido.
* **Orden:** alfabético ascendente por `name`, sin distinguir mayúsculas ni tildes (`ñ` equivale a `n`); con nombres iguales, primero el registrado antes.
* **Paginación:** `page` es un entero desde 1 (por defecto 1) y `limit` admite solo 5, 10, 25 o 50 (por defecto 10).

## 3. Especificación de API
* **`GET /api/items`** *(Requiere `Authorization: Bearer <token>`)*
  * *Query Params opcionales:* `?search={texto}&category={categoria}&page={pagina}&limit={cantidad}`
  * *Respuestas:*
    * `200 OK`:
      ```json
      {
        "metrics": {
          "total_items": 10,
          "total_investment": 450.75
        },
        "items": [ ... ],
        "total_results": 7,
        "page": 1,
        "limit": 10
      }
      ```
    * Cada elemento de `items` tiene `{id, name, category, description, cost_price, quantity, is_public, image_url, created_at}`, como en RF-02. `total_results` es el número de ítems (registros) que cumplen la búsqueda y la categoría. Una página fuera de rango devuelve `items` vacío.
    * `401 Unauthorized`: `{"detail": "No autenticado"}`, en los mismos casos que RF-02.
    * `422 Unprocessable Entity`: `category`, `page` o `limit` inválidos, con el formato por defecto de FastAPI.

## 4. Requisitos de Interfaz y Testabilidad (UI)
* Ruta protegida: `/dashboard`. Si no hay sesión, redirige a `/login`.
* Debe incluir un enlace o botón directo para abrir la vitrina pública del usuario (`/showcase/{username}`).
* Diseño responsivo: `/dashboard` y sus modales se renderizan sin desbordamientos horizontales ni solapamiento de tarjetas en resoluciones Desktop (`1920x1080`) y Mobile (`375x812`), verificado en Chromium.
* Tarjetas: foto, `name`, `category`, `quantity`, `cost_price` por unidad y etiqueta "Público" o "Privado". No muestran `description`.
* Montos: la inversión total y el precio se muestran como `S/ 1,234.50` (coma de miles, punto y 2 decimales).
* Búsqueda y filtro: la búsqueda se aplica 300 ms después de dejar de escribir. `filter-category-select` muestra "Todas las categorías" por defecto y las cinco categorías, y se aplica al elegir.
* Paginación: `page-size-select` ("Ítems por página") ofrece 5, 10, 25 y 50, con 10 por defecto, y se muestra siempre. `btn-prev-page`, `btn-next-page` y `pagination-info` ("Página X de Y") solo aparecen si hay 2 o más páginas; "anterior" se deshabilita en la primera y "siguiente" en la última. Cambiar la búsqueda, la categoría o el tamaño vuelve a la página 1.
* Sin tarjetas: sin ítems registrados, `dashboard-empty-state` muestra "Aún no tienes ítems"; con búsqueda o filtro sin resultados, `dashboard-no-results` muestra "No se encontraron ítems".
* Tras registrar un ítem se recargan métricas y lista conservando búsqueda, categoría, tamaño y página.
* Carga y errores: mientras se espera se muestra "Cargando..."; ante un error `500` o sin conexión, `dashboard-error-msg` muestra "No se pudo completar la solicitud. Inténtalo de nuevo"; ante `401` se borra el token y se redirige a `/login`.
* `btn-view-showcase` navega en la misma pestaña. El contenido de la vitrina pertenece a RF-05.
* Atributos obligatorios:
  * `data-testid="metric-total-items"`
  * `data-testid="metric-total-investment"`
  * `data-testid="filter-search-input"`
  * `data-testid="filter-category-select"`
  * `data-testid="btn-view-showcase"`
  * `data-testid="private-item-card-{id}"`
  * `data-testid="page-size-select"`
  * `data-testid="btn-prev-page"`
  * `data-testid="btn-next-page"`
  * `data-testid="pagination-info"`
  * `data-testid="dashboard-empty-state"`
  * `data-testid="dashboard-no-results"`
  * `data-testid="dashboard-error-msg"`
