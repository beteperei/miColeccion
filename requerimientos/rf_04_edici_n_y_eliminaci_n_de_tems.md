# RF-04: Edición y Eliminación de Ítems

**Estado:** Pendiente

## 1. Descripción
El propietario de una colección debe poder actualizar los datos de sus figuras existentes (incluyendo su estado de privacidad y fotografía) o eliminarlas definitivamente de su inventario.

## 2. Reglas de Negocio
* **Control de Propiedad (Prevención de IDOR):** Antes de ejecutar cualquier actualización o borrado, el backend debe verificar que `item.user_id == current_user.id`. Si no coincide, debe rechazar la operación con HTTP `403`.
* **Actualización de Imagen:** Al editar un ítem, si no se envía un nuevo archivo en `image`, se conserva la imagen anterior. Si se envía uno nuevo, se valida (JPG/PNG/WebP, máx. 5 MB) y se reemplaza.
* **Confirmación en UI:** La eliminación desde la interfaz gráfica debe requerir un paso de confirmación mediante un modal para evitar borrados accidentales.
* **Recálculo:** Tras editar precio o eliminar un ítem, las métricas del dashboard deben actualizarse inmediatamente.

## 3. Especificación de API
* **`PUT /api/items/{id}`** *(Requiere `Authorization: Bearer <token>`)*
  * *Entrada (`multipart/form-data`):* Campos del ítem a actualizar.
  * *Respuestas:* `200 OK` (ítem actualizado), `403 Forbidden`, `404 Not Found`, `422 Unprocessable Entity`.
* **`DELETE /api/items/{id}`** *(Requiere `Authorization: Bearer <token>`)*
  * *Respuestas:* `204 No Content`, `403 Forbidden`, `404 Not Found`.

## 4. Requisitos de Interfaz y Testabilidad (UI)
* Atributos obligatorios:
  * `data-testid="btn-edit-item-{id}"`
  * `data-testid="btn-delete-item-{id}"`
  * `data-testid="confirm-delete-modal"`
  * `data-testid="btn-confirm-delete"`
  * `data-testid="btn-cancel-delete"`