# RF-02: Creación de Ítems y Subida de Imágenes

**Estado:** Pendiente

## 1. Descripción
Un usuario autenticado debe poder registrar nuevos objetos en su colección personal, especificando sus metadatos, precio de costo, visibilidad y adjuntando opcionalmente una fotografía.

## 2. Reglas de Negocio
* **Campos Obligatorios:** `name` (2 a 100 caracteres), `category` (ej. *Figuras*, *Cómics*, *Cartas*, *Videojuegos*, *Otros*) y `cost_price`.
* **Validación de Precio:** `cost_price` debe ser un número decimal con hasta 2 decimales y mayor o igual a `0.00`. No se permiten valores negativos.
* **Visibilidad:** El campo booleano `is_public` determina si el objeto aparecerá en la vitrina pública. Por defecto es `false`.
* **Gestión de Archivos:**
  * La imagen es opcional. Si no se envía, el sistema asignará `/static/placeholder.png`.
  * Formatos permitidos: `.jpg`, `.jpeg`, `.png`, `.webp`.
  * Peso máximo permitido: **5 MB**.
  * Los archivos válidos se guardan en el volumen local `/uploads` con un nombre único generado (ej. UUID) para evitar colisiones.

## 3. Especificación de API
* **`POST /api/items`** *(Requiere `Authorization: Bearer <token>`)*
  * *Entrada (`multipart/form-data`):* `name`, `category`, `description` (opcional), `cost_price`, `is_public`, `image` (archivo opcional).
  * *Respuestas:*
    * `201 Created`: Objeto JSON del ítem creado incluyendo `image_url`.
    * `400 Bad Request`: Extensión de imagen no soportada o archivo mayor a 5 MB.
    * `401 Unauthorized`: Token ausente o inválido.
    * `422 Unprocessable Entity`: Campos obligatorios faltantes o `cost_price < 0`.

## 4. Requisitos de Interfaz y Testabilidad (UI)
* Formulario accesible desde un modal o vista en `/dashboard`.
* Atributos obligatorios:
  * `data-testid="btn-open-create-modal"`
  * `data-testid="item-name-input"`
  * `data-testid="item-category-select"`
  * `data-testid="item-desc-input"`
  * `data-testid="item-price-input"`
  * `data-testid="item-public-toggle"`
  * `data-testid="item-image-input"`
  * `data-testid="item-save-btn"`