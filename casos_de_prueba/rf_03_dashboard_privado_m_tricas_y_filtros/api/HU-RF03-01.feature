# language: es
# Los ítems se crean con POST /api/items. Salvo que se indique otra cosa: category "Figuras", cost_price "1.00", quantity "1", is_public "false".
# "N ítems numerados" son "Item 01" a "Item N" (dos dígitos): su orden alfabético es el numérico.
@RF03 @HU-RF03-01
Característica: Listar los ítems propios

  Antecedentes:
    Dado que los datos se reiniciaron
    Y existe el usuario "ana_01" y tiene un token válido

  # ID: TC-API-RF03-01-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF03-01-001 @CA-01 @CA-05 @happy-path @api @smoke @riesgo-alto
  Escenario: Listar los ítems públicos y privados con todos sus campos
    # Precondiciones
    Dado que "ana_01" registró el ítem público "Goku SSJ" (description "Edición limitada", cost_price "45.50", quantity "3") y el ítem privado "Vegeta"
    # Pasos
    Cuando se envía GET /api/items con su token
      # Datos de entrada: token de "ana_01"
    # Resultado esperado
    Entonces la respuesta es 200 y cumple el esquema del requerimiento
    Y "items" contiene los dos ítems, con los mismos "id", "name", "category", "description", "cost_price", "quantity", "is_public", "image_url" y "created_at" del 201
    Y "total_results" es 2, "page" 1 y "limit" 10

  # ID: TC-API-RF03-01-002
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF03-01-002 @CA-02 @negativo @api @smoke @riesgo-alto
  Escenario: Devolver solo los ítems del usuario del token
    # Precondiciones
    Dado que "ana_01" tiene "Goku SSJ" y "Vegeta"
    Y que "beto_02" tiene "Naruto" (público), "Luffy" y "Zoro"
    # Pasos
    Cuando cada usuario envía GET /api/items con su token
      # Datos de entrada: tokens de "ana_01" y de "beto_02"
    # Resultado esperado
    Entonces la respuesta de "ana_01" contiene solo "Goku SSJ" y "Vegeta", con "total_results" 2
    Y la respuesta de "beto_02" contiene solo "Luffy", "Naruto" y "Zoro", con "total_results" 3

  # ID: TC-API-RF03-01-003
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF03-01-003 @CA-02 @negativo @api @regresion @riesgo-alto
  Escenario: Ignorar un user_id ajeno enviado como parámetro
    # Precondiciones
    Dado que "ana_01" tiene "Goku SSJ" y "beto_02" tiene "Naruto"
    # Pasos
    Cuando se envía GET /api/items?user_id=<id de "beto_02"> con el token de "ana_01"
      # Datos de entrada: user_id = id de "beto_02"
    # Resultado esperado
    Entonces la respuesta es 200 y contiene solo "Goku SSJ"

  # ID: TC-API-RF03-01-004
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF03-01-004 @CA-03 @edge-case @api @regresion @riesgo-medio
  Escenario: Devolver una lista vacía a un usuario sin ítems
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/items con su token
      # Datos de entrada: token de "ana_01"
    # Resultado esperado
    Entonces la respuesta es 200
    Y "items" es [], "total_results" 0, "page" 1 y "limit" 10

  # ID: TC-API-RF03-01-005
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF03-01-005 @CA-04 @negativo @api @smoke @riesgo-alto
  Esquema del escenario: Rechazar la consulta sin un token válido: <autorizacion>
    # Precondiciones
    Dado que "ana_01" tiene un ítem
    # Pasos
    Cuando se envía GET /api/items <autorizacion>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces la respuesta es 401 con {"detail": "No autenticado"}

    # Datos de entrada
    Ejemplos:
      | autorizacion                           |
      | sin cabecera Authorization             |
      | con un esquema que no es Bearer        |
      | con un token que no es un JWT          |
      | con un token firmado con otra clave    |
      | con un token sin firma (alg none)      |
      | con un token con el contenido alterado |
      | con un token vencido                   |
      | con un token de un usuario inexistente |
      | con un token de un usuario inactivo    |
      | con un token cuyo username no coincide |

  # ID: TC-API-RF03-01-006
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF03-01-006 @CA-04 @CA-11 @negativo @api @regresion @riesgo-alto
  Escenario: Responder 401 antes que 422
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/items?limit=abc&page=0&category=Monedas sin cabecera Authorization
      # Datos de entrada: limit abc, page 0, category Monedas
    # Resultado esperado
    Entonces la respuesta es 401 con {"detail": "No autenticado"}

  # ID: TC-API-RF03-01-007
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF03-01-007 @CA-06 @happy-path @api @regresion @riesgo-medio
  Escenario: Ordenar por nombre sin distinguir mayúsculas ni tildes
    # Precondiciones
    Dado que "ana_01" registró, en este orden, "casa", "Botón", "árbol", "Ñandú", "Oso" y "Casa"
    # Pasos
    Cuando se envía GET /api/items con su token
      # Datos de entrada: token de "ana_01"
    # Resultado esperado
    Entonces los nombres llegan en el orden "árbol", "Botón", "casa", "Casa", "Ñandú", "Oso"

  # ID: TC-API-RF03-01-008
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF03-01-008 @CA-07 @edge-case @api @smoke @riesgo-medio
  Escenario: Paginar de a 10 ítems por defecto
    # Precondiciones
    Dado que "ana_01" tiene 12 ítems numerados
    # Pasos
    Cuando se envía GET /api/items sin page ni limit
      # Datos de entrada: token de "ana_01"
    # Resultado esperado
    Entonces "items" contiene de "Item 01" a "Item 10", en orden
    Y "total_results" es 12, "page" 1 y "limit" 10

  # ID: TC-API-RF03-01-009
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF03-01-009 @CA-08 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: Devolver <limit> ítems con un tamaño de página permitido
    # Precondiciones
    Dado que "ana_01" tiene 60 ítems numerados
    # Pasos
    Cuando se envía GET /api/items?limit=<limit>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces "items" contiene de "Item 01" al ítem número <limit>
    Y "limit" es <limit> y "total_results" 60

    # Datos de entrada
    Ejemplos:
      | limit |
      | 5     |
      | 10    |
      | 25    |
      | 50    |

  # ID: TC-API-RF03-01-010
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF03-01-010 @CA-09 @happy-path @api @regresion @riesgo-medio
  Escenario: Devolver los ítems restantes en la segunda página
    # Precondiciones
    Dado que "ana_01" tiene 12 ítems numerados
    # Pasos
    Cuando se envía GET /api/items?page=2
      # Datos de entrada: page 2
    # Resultado esperado
    Entonces "items" contiene solo "Item 11" y "Item 12", en orden
    Y "total_results" es 12 y "page" 2

  # ID: TC-API-RF03-01-011
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF03-01-011 @CA-10 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: Devolver una lista vacía en la página <page>
    # Precondiciones
    Dado que "ana_01" tiene 12 ítems numerados
    # Pasos
    Cuando se envía GET /api/items?page=<page>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces la respuesta es 200
    Y "items" es [], "total_results" 12 y "page" <page>

    # Datos de entrada
    Ejemplos:
      | page                 |
      | 3                    |
      | 1000                 |
      | 99999999999999999999 |

  # ID: TC-API-RF03-01-012
  # Tipo: Negativo
  # Técnica: BVA
  @TC-API-RF03-01-012 @CA-11 @negativo @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar el parámetro de paginación <parametro>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/items?<parametro>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces la respuesta es 422 con el formato de FastAPI e indica el parámetro

    # Datos de entrada
    Ejemplos:
      | parametro |
      | limit=0   |
      | limit=4   |
      | limit=6   |
      | limit=9   |
      | limit=11  |
      | limit=20  |
      | limit=24  |
      | limit=26  |
      | limit=49  |
      | limit=51  |
      | limit=100 |
      | limit=abc |
      | page=0    |
      | page=-1   |
      | page=1.5  |
      | page=abc  |

  # ID: TC-API-RF03-01-013
  # Tipo: Positivo
  # Técnica: Predicción de errores
  @TC-API-RF03-01-013 @CA-06 @CA-09 @happy-path @api @regresion @riesgo-medio
  Escenario: Recorrer todas las páginas sin repetir ni omitir ítems
    # Precondiciones
    Dado que "ana_01" tiene 7 ítems de nombre "Copia" y 5 ítems numerados
    # Pasos
    Cuando se envían GET /api/items?limit=5 con page 1, 2 y 3
      # Datos de entrada: limit 5; page 1 a 3
    # Resultado esperado
    Entonces las páginas tienen 5, 5 y 2 ítems
    Y juntas contienen los 12 ids sin repetidos, con las "Copia" primero y en el orden en que se registraron

  # ID: TC-API-RF03-01-014
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF03-01-014 @CA-11 @negativo @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar el parámetro de paginación vacío <parametro>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/items?<parametro>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces la respuesta es 422 con el formato de FastAPI e indica el parámetro

    # Datos de entrada
    Ejemplos:
      | parametro |
      | page=     |
      | limit=    |
