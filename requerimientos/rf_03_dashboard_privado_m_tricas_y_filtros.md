# RF-03: Dashboard Privado, Métricas y Filtros

**Estado:** Pendiente

## 1. Descripción
El panel privado del coleccionista debe listar todos sus ítems registrados (públicos y privados), mostrar métricas financieras calculadas y permitir filtrar y buscar objetos de forma ágil.

## 2. Reglas de Negocio
* **Aislamiento de Datos:** Un usuario solo puede visualizar en su dashboard los ítems asociados a su propio `user_id`.
* **Cálculo de Métricas:**
  * *Total de Ítems:* Total de piezas en el inventario del usuario: suma de `quantity` de todos sus ítems ($\sum \text{quantity}$).
  * *Inversión Total:* Suma aritmética exacta de `cost_price` (precio por unidad) multiplicado por `quantity` de todos sus ítems ($\sum \text{cost\_price} \times \text{quantity}$).
* **Filtrado y Búsqueda:** El sistema debe soportar filtrado por coincidencia exacta de `category` y búsqueda parcial (insensible a mayúsculas/minúsculas) por `name`.

## 3. Especificación de API
* **`GET /api/items`** *(Requiere `Authorization: Bearer <token>`)*
  * *Query Params opcionales:* `?search={texto}&category={categoria}`
  * *Respuestas:*
    * `200 OK`:
      ```json
      {
        "metrics": {
          "total_items": 10,
          "total_investment": 450.75
        },
        "items": [ ... ]
      }
      ```
    * `401 Unauthorized`: Usuario no autenticado.

## 4. Requisitos de Interfaz y Testabilidad (UI)
* Ruta protegida: `/dashboard`. Si no hay sesión, redirige a `/login`.
* Debe incluir un enlace o botón directo para abrir la vitrina pública del usuario (`/showcase/{username}`).
* Diseño responsivo: `/dashboard` y sus modales se renderizan sin desbordamientos horizontales ni solapamiento de tarjetas en resoluciones Desktop (`1920x1080`) y Mobile (`375x812`), verificado en Chromium.
* Atributos obligatorios:
  * `data-testid="metric-total-items"`
  * `data-testid="metric-total-investment"`
  * `data-testid="filter-search-input"`
  * `data-testid="filter-category-select"`
  * `data-testid="btn-view-showcase"`
  * `data-testid="private-item-card-{id}"`