# language: es
# Los usuarios se crean con POST /api/auth/register y los ítems con POST /api/items. Los 120 ítems públicos se crean con POST /api/items; "inactivo_01" se marca con is_active false en la base de datos (no hay endpoint).
# GET /api/showcase/{username} no lleva cabecera Authorization en ningún caso.
@RF05 @HU-RF05-01
Característica: Consultar la vitrina pública de un usuario por API

  Antecedentes:
    Dado que los datos se reiniciaron
    Y existe el usuario "ana_01" con show_quantity true
    Y "ana_01" tiene 3 ítems públicos (A, B, C) y 2 ítems privados, con cost_price 50.00

  # ID: TC-API-RF05-01-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF05-01-001 @CA-01 @happy-path @api @smoke @riesgo-alto
  Escenario: Consultar la vitrina sin Authorization
    # Precondiciones: las de los antecedentes
    Cuando se envía GET /api/showcase/ana_01 sin cabecera Authorization
      # Datos de entrada: username "ana_01"
    Entonces la respuesta es 200
    Y el cuerpo tiene "username" "ana_01" y "total_public_items" 3
    Y "items" tiene 3 elementos

  # ID: TC-API-RF05-01-002
  # Tipo: Positivo
  # Técnica: Tabla de Decisión
  @TC-API-RF05-01-002 @CA-02 @happy-path @api @smoke @riesgo-alto
  Escenario: Devolver solo los ítems públicos
    # Precondiciones: las de los antecedentes
    Cuando se envía GET /api/showcase/ana_01
      # Datos de entrada: username "ana_01"
    Entonces los "id" de "items" son exactamente los de A, B y C
    Y ningún elemento es un ítem privado

  # ID: TC-API-RF05-01-003
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF05-01-003 @CA-03 @happy-path @api @regresion @riesgo-medio
  Escenario: Devolver exactamente los campos del contrato con show_quantity true
    # Precondiciones: las de los antecedentes
    Cuando se envía GET /api/showcase/ana_01
      # Datos de entrada: username "ana_01"
    Entonces el cuerpo tiene exactamente "username", "total_public_items" e "items"
    Y cada elemento tiene exactamente "id", "name", "category", "description", "image_url" y "quantity", con el tipo del contrato

  # ID: TC-API-RF05-01-004
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF05-01-004 @CA-04 @negativo @api @smoke @riesgo-alto
  Esquema del escenario: No exponer cost_price con show_quantity <cantidad>
    # Precondiciones
    Dado que show_quantity de "ana_01" vale <cantidad>
    # Pasos
    Cuando se envía GET /api/showcase/ana_01
    # Resultado esperado
    Entonces ni el cuerpo ni ningún elemento contienen la clave "cost_price"
    Y el texto de la respuesta no contiene "50.00"

    # Datos de entrada
    Ejemplos:
      | cantidad |
      | true     |
      | false    |

  # ID: TC-API-RF05-01-005
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF05-01-005 @CA-05 @negativo @api @smoke @riesgo-medio
  Escenario: Responder 404 para un usuario inexistente
    # Precondiciones: las de los antecedentes
    Cuando se envía GET /api/showcase/no_existe
      # Datos de entrada: username "no_existe"
    Entonces la respuesta es 404

  # ID: TC-API-RF05-01-006
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF05-01-006 @CA-06 @negativo @api @regresion @riesgo-alto
  Escenario: Responder igual para un usuario inactivo y uno inexistente
    # Precondiciones
    Dado que "inactivo_01" tiene is_active false y un ítem público
    # Pasos
    Cuando se envían GET /api/showcase/inactivo_01 y GET /api/showcase/no_existe
      # Datos de entrada: "inactivo_01" y "no_existe"
    # Resultado esperado
    Entonces ambas respuestas son 404 con el mismo cuerpo

  # ID: TC-API-RF05-01-007
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF05-01-007 @CA-07 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: Consultar un usuario con <situacion>
    # Precondiciones
    Dado que "sin_items" está activo y <situacion>
    # Pasos
    Cuando se envía GET /api/showcase/sin_items
    # Resultado esperado
    Entonces la respuesta es 200 con "total_public_items" 0 e "items" vacío

    # Datos de entrada
    Ejemplos:
      | situacion                        |
      | no tiene ítems                   |
      | solo tiene ítems privados        |

  # ID: TC-API-RF05-01-008
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF05-01-008 @CA-08 @negativo @api @smoke @riesgo-alto
  Escenario: No mezclar ítems de otro usuario
    # Precondiciones
    Dado que "beto_02" tiene un ítem público "Vegeta"
    # Pasos
    Cuando se envía GET /api/showcase/ana_01
      # Datos de entrada: username "ana_01"
    # Resultado esperado
    Entonces ningún elemento de "items" es "Vegeta" ni tiene el id del ítem de "beto_02"
    Y "total_public_items" es 3

  # ID: TC-API-RF05-01-009
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF05-01-009 @CA-09 @happy-path @api @regresion @riesgo-medio
  Escenario: Paginar una vitrina de 120 ítems
    # Precondiciones
    Dado que "ana_01" tiene 120 ítems públicos
    # Pasos
    Cuando se envían GET /api/showcase/ana_01?page=1&limit=50 y GET /api/showcase/ana_01?page=2&limit=50
      # Datos de entrada: page 1 y 2, limit 50
    # Resultado esperado
    Entonces la página 2 tiene 50 elementos distintos de los de la página 1
    Y "total_public_items" es 120 en ambas

  # ID: TC-API-RF05-01-010
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF05-01-010 @CA-10 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: Consultar la página <page> con 3 ítems públicos
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/showcase/ana_01?page=<page>&limit=50
    # Resultado esperado
    Entonces la respuesta es 200 con "items" vacío y "total_public_items" 3

    # Datos de entrada
    Ejemplos:
      | page       |
      | 2          |
      | 5          |
      | 99999999999 |

  # ID: TC-API-RF05-01-011
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF05-01-011 @CA-11 @edge-case @api @smoke @riesgo-medio
  Esquema del escenario: Validar page=<page> y limit=<limit>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/showcase/ana_01?page=<page>&limit=<limit>
    # Resultado esperado
    Entonces la respuesta es <codigo>
    Y si es 422 el cuerpo tiene el formato por defecto de FastAPI

    # Datos de entrada
    Ejemplos:
      | page | limit | codigo |
      | 1    | 1     | 200    |
      | 1    | 100   | 200    |
      | 1    | 101   | 422    |
      | 0    | 50    | 422    |
      | -1   | 50    | 422    |
      | 1    | 0     | 422    |
      | 1    | abc   | 422    |
      | abc  | 50    | 422    |

  # ID: TC-API-RF05-01-012
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF05-01-012 @CA-12 @happy-path @api @regresion @riesgo-medio
  Escenario: Aplicar page 1 y limit 50 por defecto
    # Precondiciones
    Dado que "ana_01" tiene 120 ítems públicos
    # Pasos
    Cuando se envía GET /api/showcase/ana_01 sin page ni limit
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "items" tiene 50 elementos, los mismos que con page=1&limit=50
    Y el cuerpo no tiene los campos "page" ni "limit"

  # ID: TC-API-RF05-01-013
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF05-01-013 @CA-13 @happy-path @api @smoke @riesgo-medio
  Escenario: Ordenar del más reciente al más antiguo
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/showcase/ana_01
      # Datos de entrada: ítems A, B y C creados en ese orden
    # Resultado esperado
    Entonces "items" va en el orden C, B, A

  # ID: TC-API-RF05-01-014
  # Tipo: Límite
  # Técnica: EP
  @TC-API-RF05-01-014 @CA-14 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: Normalizar el username de la ruta "<ruta>"
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/showcase/<ruta>
    # Resultado esperado
    Entonces la respuesta es <codigo>
    Y si es 200 "username" es "ana_01"
    Y si es 404 el cuerpo es {"detail": "Vitrina no encontrada"}

    # Datos de entrada
    Ejemplos:
      | ruta         | codigo |
      | ANA_01       | 200    |
      | %20ana_01%20 | 200    |
      | a%20b        | 404    |
      | x            | 404    |
      | ana-01       | 404    |

  # ID: TC-API-RF05-01-015
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF05-01-015 @CA-15 @negativo @api @smoke @riesgo-medio
  Escenario: Devolver el cuerpo del 404 especificado
    # Precondiciones: las de los antecedentes
    Cuando se envía GET /api/showcase/no_existe
      # Datos de entrada: username "no_existe"
    Entonces el cuerpo es {"detail": "Vitrina no encontrada"}

  # ID: TC-API-RF05-01-016
  # Tipo: Positivo
  # Técnica: Tabla de Decisión
  @TC-API-RF05-01-016 @CA-16 @happy-path @api @regresion @riesgo-medio
  Escenario: Omitir quantity cuando show_quantity es false
    # Precondiciones
    Dado que show_quantity de "ana_01" vale false
    # Pasos
    Cuando se envía GET /api/showcase/ana_01
      # Datos de entrada: username "ana_01"
    # Resultado esperado
    Entonces ningún elemento de "items" tiene la clave "quantity"
    Y cada elemento tiene exactamente "id", "name", "category", "description" e "image_url"

  # ID: TC-API-RF05-01-017
  # Tipo: Límite
  # Técnica: EP
  @TC-API-RF05-01-017 @CA-03 @edge-case @api @regresion @riesgo-bajo
  Escenario: Conservar description null en la respuesta
    # Precondiciones
    Dado que "ana_01" tiene un ítem público sin description
    # Pasos
    Cuando se envía GET /api/showcase/ana_01
      # Datos de entrada: username "ana_01"
    # Resultado esperado
    Entonces el elemento sin description tiene la clave "description" con valor null
