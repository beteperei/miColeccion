# RF-06: Endpoints de Soporte para Automatización QA (Enablers)

**Estado:** Pendiente

## 1. Descripción
Para garantizar ejecuciones deterministas en suites E2E y facilitar la preparación de escenarios masivos para pruebas de carga e IA, el sistema debe exponer endpoints administrativos de control de datos en entornos no productivos.

## 2. Reglas de Negocio
* **Control de Entorno:** Estos endpoints **solo** deben registrarse y estar disponibles cuando la variable de entorno `ENV` sea igual a `development` o `test`. En `production` deben devolver `404 Not Found`.
* **Tablas:** RF-06 crea las tablas `users` e `items`, con los campos que definen RF-01 y RF-02, incluidas la columna `quantity` en `items` y la columna `show_quantity` (por defecto `true`) en `users`.
* **Limpieza Determinista (`reset`):** Debe truncar las tablas `items` y `users` (reiniciando secuencias de IDs) y eliminar archivos subidos en `/uploads` (conservando `placeholder.png`).
* **Poblado Masivo (`seed`):** Debe crear un usuario de prueba predecible e insertar $N$ ítems válidos en lote (*bulk insert*) para medir tiempos de respuesta bajo volumen de datos. El email del usuario de prueba es `{username}@example.com`. Los ítems creados son públicos (`is_public = true`), tienen `quantity = 1` y usan la imagen placeholder.

## 3. Especificación de API
* **`POST /api/test/reset`**
  * *Respuestas:* `200 OK` -> `{"status": "reset_complete"}`
* **`POST /api/test/seed`**
  * *Query Params:* `?username=qa_collector&items=100`
  * *Respuestas:*
    * `201 Created` -> `{"username": "qa_collector", "email": "qa_collector@example.com", "password": "TestPassword123!", "items_created": 100}`
* **`GET /api/health`** *(Activo en todos los entornos)*
  * *Respuestas:* `200 OK` -> `{"status": "ok", "database": "connected"}`