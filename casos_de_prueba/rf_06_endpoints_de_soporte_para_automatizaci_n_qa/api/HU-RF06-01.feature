# language: es
@RF06 @HU-RF06-01
Característica: Reiniciar los datos del entorno de pruebas por API

  # ID: TC-API-RF06-01-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF06-01-001 @CA-01 @happy-path @api @smoke @riesgo-alto
  Escenario: Reiniciar el entorno con datos existentes
    # Precondiciones
    Dado que ENV es "development" y existen 2 usuarios y 5 ítems
    # Pasos
    Cuando se envía POST /api/test/reset
      # Datos de entrada: sin cuerpo
    # Resultado esperado
    Entonces la respuesta es 200 con {"status": "reset_complete"}

  # ID: TC-API-RF06-01-002
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF06-01-002 @CA-02 @happy-path @api @smoke @riesgo-alto
  Escenario: Vaciar las tablas users e items
    # Precondiciones
    Dado que existen 2 usuarios y 5 ítems
    # Pasos
    Cuando se envía POST /api/test/reset
      # Datos de entrada: sin cuerpo
    # Resultado esperado
    Entonces las tablas "users" e "items" tienen 0 filas

  # ID: TC-API-RF06-01-003
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF06-01-003 @CA-03 @happy-path @api @regresion @riesgo-alto
  Esquema del escenario: Borrar físicamente a los usuarios <estado>
    # Precondiciones
    Dado que "ana_01" está registrada y <estado>
    # Pasos
    Cuando se envía POST /api/test/reset
    # Resultado esperado
    Entonces no existe ninguna fila de "ana_01" en "users"

    # Datos de entrada
    Ejemplos:
      | estado       |
      | activa       |
      | desactivada  |

  # ID: TC-API-RF06-01-004
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF06-01-004 @CA-04 @happy-path @api @regresion @riesgo-medio
  Escenario: Reiniciar las secuencias de IDs
    # Precondiciones
    Dado que se crearon 2 usuarios y 3 ítems antes del reinicio
    # Pasos
    Cuando se envía POST /api/test/reset y luego se registra "ana_01" y se crea un ítem
      # Datos de entrada: usuario ana_01 e ítem "Goku" de categoría Figuras con cost_price 50.00
    # Resultado esperado
    Entonces el usuario y el ítem nuevos tienen id 1

  # ID: TC-API-RF06-01-005
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF06-01-005 @CA-05 @happy-path @api @regresion @riesgo-alto
  Escenario: Limpiar /uploads conservando el placeholder
    # Precondiciones
    Dado que /uploads contiene "placeholder.png" y 3 imágenes con nombre UUID
    # Pasos
    Cuando se envía POST /api/test/reset
    # Resultado esperado
    Entonces /uploads contiene únicamente "placeholder.png"
    Y GET /static/placeholder.png responde 200
    Y GET /static/<uuid>.<ext> de cada imagen eliminada responde 404

  # ID: TC-API-RF06-01-006
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF06-01-006 @CA-06 @happy-path @api @regresion @riesgo-alto
  Escenario: Invalidar los tokens previos
    # Precondiciones
    Dado que "ana_01" tiene un token vigente
    # Pasos
    Cuando se envía POST /api/test/reset
    # Resultado esperado
    Entonces POST /api/items con ese token responde 401

  # ID: TC-API-RF06-01-007
  # Tipo: Límite
  # Técnica: EP
  @TC-API-RF06-01-007 @CA-07 @edge-case @api @regresion @riesgo-bajo
  Escenario: Reiniciar un entorno ya vacío
    # Precondiciones
    Dado que las tablas ya están vacías y /uploads solo tiene "placeholder.png"
    # Pasos
    Cuando se envía POST /api/test/reset dos veces seguidas
    # Resultado esperado
    Entonces ambas respuestas son 200 con {"status": "reset_complete"}

  # ID: TC-API-RF06-01-008
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF06-01-008 @CA-08 @happy-path @api @smoke @riesgo-medio
  Escenario: Reiniciar sin autenticación
    # Precondiciones
    Dado que la petición no lleva cabecera Authorization
    # Pasos
    Cuando se envía POST /api/test/reset
    # Resultado esperado
    Entonces la respuesta es 200
