# RF-06: Endpoints de Soporte para Automatización QA (Enablers)

**Estado:** Listo para pruebas

## 1. Descripción
Para garantizar ejecuciones deterministas en suites E2E y facilitar la preparación de escenarios masivos para pruebas de carga e IA, el sistema debe exponer endpoints administrativos de control de datos en entornos no productivos.

## 2. Reglas de Negocio
* **Control de Entorno:** Estos endpoints **solo** deben registrarse y estar disponibles cuando la variable de entorno `ENV` sea igual a `development` o `test`. En `production`, o con cualquier otro valor de `ENV` distinto de `development` y `test` (por ejemplo `staging`), deben devolver `404 Not Found` con el cuerpo por defecto de FastAPI `{"detail": "Not Found"}`. Si `ENV` no está definida, se aplica el valor por defecto `development` de la configuración del backend.
* **Autenticación:** `reset` y `seed` no requieren token; solo los restringe `ENV`.
* **Tablas:** RF-06 no crea tablas: usa `users`, creada por RF-01, e `items`, creada por RF-02, que también agrega a `users` las columnas `show_quantity` e `is_active`.
* **Limpieza Determinista (`reset`):** Debe truncar las tablas `items` y `users` (reiniciando secuencias de IDs) y eliminar archivos subidos en `/uploads` (conservando `placeholder.png`). Borra físicamente a los usuarios, como excepción a la eliminación lógica que solo existe en `development` y `test`.
* **Poblado Masivo (`seed`):** Debe crear un usuario de prueba predecible e insertar $N$ ítems válidos en lote (*bulk insert*) para medir tiempos de respuesta bajo volumen de datos. El email del usuario de prueba es `{username}@example.com`. Los ítems creados son públicos (`is_public = true`), tienen `quantity = 1` y usan la imagen placeholder. El usuario se crea con `is_active = true` y `show_quantity = true`. Los ítems se llaman `Item 1` a `Item N`, rotan las 5 categorías de RF-02 en orden (`Figuras`, `Cómics`, `Cartas`, `Videojuegos`, `Otros`), tienen `cost_price = 10.00` y `description = null`, y su `created_at` crece con el número de ítem. `seed` no limpia datos previos. Si el usuario ya existe, responde `400` y no crea nada.

## 3. Especificación de API
* **`POST /api/test/reset`**
  * *Respuestas:* `200 OK` -> `{"status": "reset_complete"}`
* **`POST /api/test/seed`**
  * *Query Params:* `?username=qa_collector&items=100`. `username` por defecto `qa_collector` e `items` por defecto `100`. `items` es un entero de 0 a 10000. `username` se normaliza y valida con las reglas de RF-01 (se quitan espacios de los extremos y se pasa a minúsculas; solo `a-z`, `0-9` y `_`, con al menos una letra, de 3 a 30 caracteres); el valor normalizado es el que se guarda y se devuelve.
  * *Respuestas:*
    * `201 Created` -> `{"username": "qa_collector", "email": "qa_collector@example.com", "password": "TestPassword123!", "items_created": 100}`
    * `400 Bad Request` -> `{"detail": "El nombre de usuario ya está registrado"}` si el `username` ya existe (sin distinguir mayúsculas).
    * `422 Unprocessable Entity` -> `username` o `items` inválidos, con el formato por defecto de FastAPI.
* **`GET /api/health`** *(Activo en todos los entornos)*
  * *Respuestas:* `200 OK` -> `{"status": "ok", "database": "connected"}`
    * `503 Service Unavailable` -> `{"status": "error", "database": "disconnected"}` si la base de datos no responde.