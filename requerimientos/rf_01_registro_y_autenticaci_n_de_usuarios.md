# RF-01: Registro y Autenticación de Usuarios

**Estado:** Completada

## 1. Descripción
El sistema debe permitir que nuevos coleccionistas se registren mediante credenciales únicas e inicien sesión para obtener un token de acceso (JWT) que proteja su inventario privado.

## 2. Reglas de Negocio
* **Unicidad:** Tanto el `username` como el `email` deben ser únicos en la base de datos. La comparación se hace sin distinguir mayúsculas. El `username` y el `email` de un usuario inactivo siguen reservados.
* **Usuarios inactivos:** Los usuarios no se eliminan físicamente, solo se desactivan. Cada usuario tiene el atributo `is_active`, `true` al registrarse. No hay pantalla ni endpoint para desactivarlo: se cambia directamente en la base de datos.
* **Formato de `username`:** El sistema quita los espacios de los extremos y lo convierte a minúsculas antes de validarlo y guardarlo. El valor resultante solo admite `a-z`, `0-9` y guion bajo `_`, con al menos una letra, sin espacios y con longitud entre 3 y 30 caracteres. Este valor definirá la URL pública `/showcase/{username}`.
* **Formato de `email`:** El sistema quita los espacios de los extremos, tanto en el registro como en el login. Formato `local@dominio.tld`, solo caracteres ASCII, máximo 254 caracteres. Se guarda en minúsculas y no distingue mayúsculas al registrarse ni al iniciar sesión.
* **Seguridad de Contraseña:** Mínimo 8 caracteres y máximo 72 bytes. Admite cualquier carácter, incluidos espacios, sin reglas de composición. Debe almacenarse utilizando un algoritmo de hashing seguro (ej. `bcrypt`).
* **Token JWT:** Al autenticarse, el backend emitirá un token firmado con HS256, con la clave de la variable de entorno `JWT_SECRET` y expiración de 24 horas (`exp`), que incluya el `user_id` (numérico) y `username` (texto) en su payload.
* **Intentos de login:** No hay límite de intentos fallidos (fuera del alcance).

## 3. Especificación de API
* **`POST /api/auth/register`**
  * *Entrada (`application/json`):* `{"username": "string", "email": "string", "password": "string"}`
  * *Respuestas:*
    * `201 Created`: `{"id": 1, "username": "string", "email": "string", "access_token": "string", "token_type": "bearer"}`. No incluye la contraseña ni su hash.
    * `400 Bad Request`: `username` o `email` duplicados: `{"detail": "El nombre de usuario ya está registrado"}` o `{"detail": "El email ya está registrado"}`. Si ambos existen, se informa el del nombre de usuario.
    * `422 Unprocessable Entity`: Campos ausentes, vacíos o con formato inválido, con el formato por defecto de FastAPI (`{"detail": [...]}` indicando el campo).
* **`POST /api/auth/login`**
  * *Entrada (`application/json`):* `{"email": "string", "password": "string"}`
  * *Respuestas:*
    * `200 OK`: `{"access_token": "string", "token_type": "bearer", "username": "string"}`
    * `401 Unauthorized`: Credenciales incorrectas: `{"detail": "Credenciales incorrectas"}`, el mismo cuerpo para email inexistente, contraseña incorrecta y usuario inactivo. El login no aplica los límites de contraseña del registro: una contraseña no vacía fuera de ellos devuelve `401`, y una de más de 72 bytes nunca se acepta, aunque sus primeros 72 bytes coincidan con la real.
    * `422 Unprocessable Entity`: Campos ausentes, vacíos o `email` mal formado, con el formato por defecto de FastAPI.

## 4. Requisitos de Interfaz y Testabilidad (UI)
* Rutas en frontend: `/login` y `/register`.
* Formularios: `/register` pide `username`, `email` y contraseña; `/login` pide `email` y contraseña. No hay confirmación de contraseña. Cada pantalla tiene un enlace a la otra.
* Sesión: tras registrarse o iniciar sesión se redirige a `/dashboard` y el token se guarda en `localStorage` con la clave `access_token`. Hay sesión si el token existe y su `exp` no ha pasado; un token vencido o ilegible se borra y se trata como sin sesión. Un usuario con sesión que entra a `/login` o `/register` es redirigido a `/dashboard`. `/dashboard` es una página provisional hasta RF-03, redirige a `/login` si no hay sesión y contiene el botón de cierre de sesión.
* Cierre de sesión: un botón borra el token y lleva a `/login`.
* Validación y errores: solo valida el backend. `auth-error-msg` muestra en español el `detail` en las respuestas `400` y `401`, y "Revisa el campo <nombre del campo>" en las `422`, con el nombre en español ("nombre de usuario", "email" o "contraseña"). Si hay varios campos inválidos, se muestra solo el primero según el orden del formulario.
* Envío en curso: `auth-submit-btn` queda deshabilitado mientras se espera la respuesta, de modo que se envía una sola solicitud.
* Fallo del servidor: ante un error `500` o sin conexión, `auth-error-msg` muestra "No se pudo completar la solicitud. Inténtalo de nuevo", el usuario permanece en la pantalla y conserva lo escrito.
* Diseño responsivo: `/login`, `/register` y `/dashboard` se renderizan sin desbordamientos horizontales en resoluciones Desktop (`1920x1080`) y Mobile (`375x812`), verificado en Chromium.
* Atributos obligatorios:
  * `data-testid="auth-username-input"`
  * `data-testid="auth-email-input"`
  * `data-testid="auth-password-input"`
  * `data-testid="auth-submit-btn"`
  * `data-testid="auth-error-msg"`
  * `data-testid="btn-logout"`
