# RF-01: Registro y Autenticación de Usuarios

**Estado:** Pendiente

## 1. Descripción
El sistema debe permitir que nuevos coleccionistas se registren mediante credenciales únicas e inicien sesión para obtener un token de acceso (JWT) que proteja su inventario privado.

## 2. Reglas de Negocio
* **Unicidad:** Tanto el `username` como el `email` deben ser únicos en la base de datos.
* **Formato de `username`:** Debe ser en minúsculas, alfanumérico (se permiten guiones bajos `_`), sin espacios y con longitud entre 3 y 30 caracteres. Este valor definirá la URL pública `/showcase/{username}`.
* **Seguridad de Contraseña:** Mínimo 8 caracteres. Debe almacenarse utilizando un algoritmo de hashing seguro (ej. `bcrypt`).
* **Token JWT:** Al autenticarse, el backend emitirá un token firmado con expiración de 24 horas que incluya el `user_id` y `username` en su payload.

## 3. Especificación de API
* **`POST /api/auth/register`**
  * *Entrada (`application/json`):* `{"username": "string", "email": "string", "password": "string"}`
  * *Respuestas:*
    * `201 Created`: Usuario creado + `access_token`.
    * `400 Bad Request`: `username` o `email` duplicados.
    * `422 Unprocessable Entity`: Formato inválido en los campos.
* **`POST /api/auth/login`**
  * *Entrada (`application/json`):* `{"email": "string", "password": "string"}`
  * *Respuestas:*
    * `200 OK`: `{"access_token": "string", "token_type": "bearer", "username": "string"}`
    * `401 Unauthorized`: Credenciales incorrectas.

## 4. Requisitos de Interfaz y Testabilidad (UI)
* Rutas en frontend: `/login` y `/register`.
* Atributos obligatorios:
  * `data-testid="auth-username-input"`
  * `data-testid="auth-email-input"`
  * `data-testid="auth-password-input"`
  * `data-testid="auth-submit-btn"`
  * `data-testid="auth-error-msg"`