# RF-02: Creación de Ítems y Subida de Imágenes

**Estado:** Listo para pruebas

## 1. Descripción
Un usuario autenticado debe poder registrar nuevos objetos en su colección personal, especificando sus metadatos, precio de costo, visibilidad y adjuntando opcionalmente una fotografía.

## 2. Reglas de Negocio
* **Campos Obligatorios:** `name`, `category` y `cost_price`.
* **Nombre:** El sistema quita los espacios de los extremos de `name` antes de validarlo y guardarlo. El valor resultante tiene entre 2 y 100 caracteres y admite cualquier carácter; un valor de solo espacios es inválido.
* **Categoría:** `category` es una lista cerrada con los valores exactos *Figuras*, *Cómics*, *Cartas*, *Videojuegos* y *Otros* (con mayúscula y tilde). Cualquier otro valor es inválido.
* **Descripción:** `description` es opcional, con un máximo de 500 caracteres. Cada salto de línea se convierte en un solo carácter (`\n`) antes de contar y guardar. Se quitan los espacios de los extremos; si no se envía o queda vacía, se guarda `null`.
* **Validación de Precio:** `cost_price` se escribe solo con dígitos y punto decimal opcional (`.5` y `5.` son válidos y valen `0.50` y `5.00`); los espacios de los extremos se quitan. Va entre `0.00` y `99999999.99`. No se permiten valores negativos, coma decimal, notación científica, `NaN` ni `Infinity`. El máximo se comprueba sobre el valor enviado (`99999999.991` es inválido). Un valor con más de 2 decimales se redondea a 2 decimales y el punto medio sube (`10.999` se guarda como `11.00` y `10.005` como `10.01`). `cost_price` es el precio por unidad.
* **Cantidad:** `quantity` es un entero entre 1 y 9999, opcional, con valor 1 por defecto; si no se envía o se envía vacío, vale 1. El 0, los negativos, los decimales y el texto son inválidos.
* **Cantidad en la vitrina:** El usuario configura, con una sola opción para todos sus ítems, si la cantidad se muestra en la vitrina pública; por defecto se muestra. La opción se cambia en la configuración de la vitrina (RF-05), no en el formulario del ítem.
* **Visibilidad:** El campo booleano `is_public` determina si el objeto aparecerá en la vitrina pública. Solo admite los textos `true` o `false`; si se omite es `false`.
* **Duplicados:** Un usuario puede tener varios ítems con el mismo nombre.
* **Gestión de Archivos:**
  * La imagen es opcional. Si no se envía, o si el archivo tiene 0 bytes, el sistema asigna `/static/placeholder.png`.
  * Formatos permitidos: `.jpg`, `.jpeg`, `.png`, `.webp`, sin distinguir mayúsculas en la extensión. El contenido debe ser realmente JPEG, PNG o WebP y coincidir con la extensión; el backend lo comprueba decodificando la imagen con Pillow, sin modificar el archivo guardado. Una imagen de más de 25 000 000 de píxeles (ancho x alto) se rechaza como formato no soportado.
  * Peso máximo permitido: **5 MB** (5 242 880 bytes, incluido), tanto por la API como desde la interfaz.
  * Los archivos válidos se guardan en el volumen local `/uploads` con un nombre único generado (ej. UUID) para evitar colisiones.
  * El archivo se guarda tal como llega, sin eliminar sus metadatos EXIF.
  * Una solicitud rechazada no crea el ítem ni guarda archivos.
  * Nginx (puerto `5173`) admite solicitudes de hasta 25 MB y el backend rechaza las imágenes de más de 5 MB. Por encima de 25 MB, Nginx responde `400` con `{"detail": "La imagen supera el máximo de 5 MB"}` sin consultar al backend, por lo que en ese caso no se aplica la precedencia de `401` y `422`.
* **Datos:** RF-02 se implementa antes que RF-06 y crea la tabla `items`. También agrega a `users` las columnas `show_quantity` (por defecto `true`) e `is_active` (por defecto `true`); en una base ya existente se agregan a mano.
* **Usuarios:** Los usuarios no se eliminan físicamente, solo se desactivan (`is_active = false`). El token de un usuario inactivo o inexistente no es válido.
* **Riesgos aceptados:**
  * `/static/<archivo>` entrega las imágenes sin autenticación, también las de ítems privados; la protección es el nombre UUID.
  * Los metadatos EXIF, incluida la ubicación GPS, se conservan y quedan visibles para quien descargue la imagen.

## 3. Especificación de API
* **`POST /api/items`** *(Requiere `Authorization: Bearer <token>`)*
  * *Entrada (`multipart/form-data`):* `name`, `category`, `description` (opcional), `cost_price`, `quantity` (opcional), `is_public`, `image` (archivo opcional).
  * *Respuestas:*
    * `201 Created`: `{id, name, category, description, cost_price, quantity, is_public, image_url, created_at}`. `cost_price` y `quantity` son números JSON e `image_url` una ruta relativa `/static/<uuid>.<ext>` (o `/static/placeholder.png`).
    * `400 Bad Request`: `{"detail": "Formato de imagen no soportado"}` (extensión no permitida, contenido que no coincide, imagen que no se puede decodificar o que supera el límite de dimensiones) o `{"detail": "La imagen supera el máximo de 5 MB"}`.
    * `401 Unauthorized`: `{"detail": "No autenticado"}` con token ausente, ilegible, con firma inválida, vencido, de un usuario inexistente o inactivo, o con un `username` que no coincide con el del usuario `user_id` en la base de datos.
    * `422 Unprocessable Entity`: Campos obligatorios faltantes o inválidos, con el formato por defecto de FastAPI (`{"detail": [...]}`).
  * *Precedencia:* Sin un token válido siempre responde `401`. Si hay errores de campos y de imagen a la vez, responde `422`. La excepción son las solicitudes de más de 25 MB por el puerto `5173`.

## 4. Requisitos de Interfaz y Testabilidad (UI)
* Formulario en un modal de `/dashboard`, que se abre con `btn-open-create-modal`.
* Al abrirse, `item-category-select` no tiene categoría seleccionada y muestra "Selecciona una categoría"; `item-public-toggle` está desactivado; `item-quantity-input`, ubicado después del precio, tiene el valor 1.
* Al guardar con éxito, el modal se cierra y `item-success-msg` muestra "Ítem guardado".
* El botón `item-cancel-btn` cierra el modal sin guardar. Al reabrirlo, el formulario está vacío.
* Selección de imagen: al elegir en `item-image-input` un archivo que no sea `.jpg`, `.jpeg`, `.png` o `.webp` (sin distinguir mayúsculas), se descarta al instante y `item-error-msg` muestra "Formato de imagen no soportado". Un archivo de más de 5 MB también se descarta al instante, con el mensaje "La imagen supera el máximo de 5 MB".
* Validación y errores: salvo la selección de imagen, solo valida el backend. `item-error-msg` muestra el `detail` en las respuestas `400` y "Revisa el campo <nombre del campo>" en las `422`, con el nombre en español ("nombre", "categoría", "descripción", "precio", "cantidad", "visibilidad" o "imagen"). Si hay varios campos inválidos, se muestra solo el primero según el orden del formulario. El modal sigue abierto y conserva lo escrito.
* Envío en curso: `item-save-btn` queda deshabilitado mientras se espera la respuesta, de modo que se envía una sola solicitud.
* Fallo del servidor: ante un error `500` o sin conexión, `item-error-msg` muestra "No se pudo completar la solicitud. Inténtalo de nuevo" y el modal conserva lo escrito.
* Sesión rechazada: ante una respuesta `401`, se borra el token y se redirige a `/login`.
* Atributos obligatorios:
  * `data-testid="btn-open-create-modal"`
  * `data-testid="item-name-input"`
  * `data-testid="item-category-select"`
  * `data-testid="item-desc-input"`
  * `data-testid="item-price-input"`
  * `data-testid="item-quantity-input"`
  * `data-testid="item-public-toggle"`
  * `data-testid="item-image-input"`
  * `data-testid="item-save-btn"`
  * `data-testid="item-success-msg"`
  * `data-testid="item-error-msg"`
  * `data-testid="item-cancel-btn"`
