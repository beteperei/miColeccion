# language: es
@RF06 @HU-RF06-02
Característica: Poblar el entorno con un usuario e ítems de prueba por API

  Antecedentes:
    Dado que los datos se reiniciaron

  # ID: TC-API-RF06-02-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF06-02-001 @CA-01 @happy-path @api @smoke @riesgo-alto
  Escenario: Poblar con el usuario qa_collector y 100 ítems
    # Pasos
    Cuando se envía POST /api/test/seed?username=qa_collector&items=100
      # Datos de entrada: username=qa_collector, items=100
    # Resultado esperado
    Entonces la respuesta es 201 con {"username": "qa_collector", "email": "qa_collector@example.com", "password": "TestPassword123!", "items_created": 100}

  # ID: TC-API-RF06-02-002
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF06-02-002 @CA-02 @happy-path @api @smoke @riesgo-alto
  Escenario: Iniciar sesión con el usuario creado
    # Precondiciones
    Dado que se ejecutó POST /api/test/seed?username=qa_collector&items=100
    # Pasos
    Cuando se envía POST /api/auth/login con email "qa_collector@example.com" y contraseña "TestPassword123!"
    # Resultado esperado
    Entonces la respuesta es 200 con "username" igual a "qa_collector" y un access_token

  # ID: TC-API-RF06-02-003
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF06-02-003 @CA-03 @happy-path @api @regresion @riesgo-medio
  Escenario: Consultar la vitrina del usuario poblado
    # Precondiciones
    Dado que se ejecutó POST /api/test/seed?username=qa_collector&items=100
    # Pasos
    Cuando se envía GET /api/showcase/qa_collector?limit=100
    # Resultado esperado
    Entonces "total_public_items" es 100
    Y cada ítem tiene "quantity" igual a 1 e "image_url" igual a "/static/placeholder.png"

  # ID: TC-API-RF06-02-004
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF06-02-004 @CA-04 @happy-path @api @regresion @riesgo-medio
  Escenario: Verificar los ítems guardados en la base
    # Precondiciones
    Dado que se ejecutó POST /api/test/seed?username=qa_collector&items=100
    # Pasos
    Cuando se consulta la tabla "items"
    # Resultado esperado
    Entonces tiene exactamente 100 filas, todas del usuario "qa_collector" y con is_public true

  # ID: TC-API-RF06-02-005
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF06-02-005 @CA-05 @edge-case @api @smoke @riesgo-alto
  Esquema del escenario: Validar items=<items>
    # Pasos
    Cuando se envía POST /api/test/seed?username=qa_collector&items=<items>
    # Resultado esperado
    Entonces la respuesta tiene el código <codigo>
    Y con 422 no se crea ningún usuario

    # Datos de entrada
    Ejemplos:
      | items | codigo |
      | 0     | 201    |
      | 1     | 201    |
      | 10000 | 201    |
      | 10001 | 422    |
      | -1    | 422    |
      | 1.5   | 422    |
      | abc   | 422    |

  # ID: TC-API-RF06-02-006
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF06-02-006 @CA-06 @happy-path @api @smoke @riesgo-medio
  Escenario: Usar los valores por defecto
    # Pasos
    Cuando se envía POST /api/test/seed sin username ni items
    # Resultado esperado
    Entonces la respuesta es 201 con "username" igual a "qa_collector" e "items_created" igual a 100

  # ID: TC-API-RF06-02-007
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF06-02-007 @CA-07 @edge-case @api @regresion @riesgo-alto
  Esquema del escenario: Validar y normalizar el username "<username>"
    # Pasos
    Cuando se envía POST /api/test/seed?username=<username>&items=1
    # Resultado esperado
    Entonces la respuesta tiene el código <codigo>
    Y el usuario guardado se llama "<guardado>" (vacío si no se crea ninguno)

    # Datos de entrada
    Ejemplos:
      | username                        | codigo | guardado                       |
      | ab                              | 422    |                                |
      | abc                             | 201    | abc                            |
      | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa  | 201    | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa |
      | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa | 422    |                                |
      | Ana_01                          | 201    | ana_01                         |
      | %20ana_01%20                    | 201    | ana_01                         |
      | ana-01                          | 422    |                                |
      | 123                             | 422    |                                |

  # ID: TC-API-RF06-02-008
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-API-RF06-02-008 @CA-08 @negativo @api @smoke @riesgo-alto
  Escenario: Rechazar un username ya registrado
    # Precondiciones
    Dado que "qa_collector" ya existe con 5 ítems
    # Pasos
    Cuando se envía POST /api/test/seed?username=qa_collector&items=10
    # Resultado esperado
    Entonces la respuesta es 400 con {"detail": "El nombre de usuario ya está registrado"}
    Y "qa_collector" sigue con 5 ítems

  # ID: TC-API-RF06-02-009
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF06-02-009 @CA-09 @negativo @api @regresion @riesgo-medio
  Escenario: Rechazar un username existente con otra capitalización
    # Precondiciones
    Dado que "qa_collector" ya existe
    # Pasos
    Cuando se envía POST /api/test/seed?username=QA_Collector&items=10
    # Resultado esperado
    Entonces la respuesta es 400 con {"detail": "El nombre de usuario ya está registrado"}

  # ID: TC-API-RF06-02-010
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF06-02-010 @CA-10 @happy-path @api @regresion @riesgo-medio
  Escenario: Verificar los datos de los ítems creados
    # Pasos
    Cuando se envía POST /api/test/seed?username=qa_collector&items=6
    # Resultado esperado
    Entonces los ítems se llaman "Item 1" a "Item 6"
    Y sus categorías son Figuras, Cómics, Cartas, Videojuegos, Otros y Figuras
    Y todos tienen cost_price 10.00, description null y quantity 1
    Y el created_at de cada ítem es posterior al del ítem anterior

  # ID: TC-API-RF06-02-011
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF06-02-011 @CA-11 @happy-path @api @regresion @riesgo-medio
  Escenario: Verificar el estado del usuario creado
    # Pasos
    Cuando se envía POST /api/test/seed?username=qa_collector&items=1
    # Resultado esperado
    Entonces el usuario tiene is_active true y show_quantity true

  # ID: TC-API-RF06-02-012
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF06-02-012 @CA-12 @edge-case @api @regresion @riesgo-bajo
  Escenario: Poblar sin ítems
    # Pasos
    Cuando se envía POST /api/test/seed?username=qa_collector&items=0
    # Resultado esperado
    Entonces la respuesta es 201 con "items_created" igual a 0
    Y el usuario "qa_collector" existe sin ítems

  # ID: TC-API-RF06-02-013
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF06-02-013 @CA-13 @happy-path @api @regresion @riesgo-bajo
  Escenario: Poblar sin autenticación
    # Precondiciones
    Dado que la petición no lleva cabecera Authorization
    # Pasos
    Cuando se envía POST /api/test/seed?username=qa_collector&items=1
    # Resultado esperado
    Entonces la respuesta es 201

  # ID: TC-API-RF06-02-014
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF06-02-014 @CA-14 @happy-path @api @regresion @riesgo-alto
  Escenario: Conservar los datos previos
    # Precondiciones
    Dado que "ana_01" existe con 2 ítems
    # Pasos
    Cuando se envía POST /api/test/seed?username=qa_collector&items=3
    # Resultado esperado
    Entonces "ana_01" sigue con sus 2 ítems
    Y la base tiene 5 ítems
