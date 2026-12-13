# language: es
# Los ítems se crean con POST /api/items. Salvo que se indique otra cosa: category "Figuras", cost_price "1.00", quantity "1", is_public "false".
@RF03 @HU-RF03-03
Característica: Filtrar y buscar ítems

  Antecedentes:
    Dado que los datos se reiniciaron
    Y existe el usuario "ana_01" y tiene un token válido
    Y "ana_01" tiene "Goku SSJ" (Figuras), "Gokú Ultra" (Cartas) y "Vegeta" (Figuras)

  # ID: TC-API-RF03-03-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF03-03-001 @CA-01 @happy-path @api @smoke @riesgo-alto
  Escenario: Buscar por parte del nombre sin distinguir mayúsculas
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/items?search=gOkU
      # Datos de entrada: search gOkU
    # Resultado esperado
    Entonces "items" contiene solo "Goku SSJ" y "Gokú Ultra"

  # ID: TC-API-RF03-03-002
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF03-03-002 @CA-02 @happy-path @api @smoke @riesgo-alto
  Esquema del escenario: Filtrar por la categoría <category>
    # Precondiciones
    Dado que "ana_01" tiene además "Muñeco" (Otros), "Batman" (Cómics) y "Zelda" (Videojuegos)
    # Pasos
    Cuando se envía GET /api/items?category=<category>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces "items" contiene solo <nombres>

    # Datos de entrada
    Ejemplos:
      | category    | nombres          |
      | Figuras     | Goku SSJ, Vegeta |
      | Cómics      | Batman           |
      | Cartas      | Gokú Ultra       |
      | Videojuegos | Zelda            |
      | Otros       | Muñeco           |

  # ID: TC-API-RF03-03-003
  # Tipo: Positivo
  # Técnica: Tabla de Decisión
  @TC-API-RF03-03-003 @CA-03 @happy-path @api @regresion @riesgo-medio
  Escenario: Combinar la búsqueda con la categoría
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/items?search=gok&category=Figuras
      # Datos de entrada: search gok, category Figuras
    # Resultado esperado
    Entonces "items" contiene solo "Goku SSJ" y "total_results" es 1

  # ID: TC-API-RF03-03-004
  # Tipo: Positivo
  # Técnica: Tabla de Decisión
  @TC-API-RF03-03-004 @CA-04 @happy-path @api @regresion @riesgo-alto
  Esquema del escenario: Mantener las métricas al filtrar y buscar con <consulta>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/items?<consulta>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces "metrics" es total_items 3 y total_investment 3.00, igual que sin parámetros

    # Datos de entrada
    Ejemplos:
      | consulta        |
      | category=Cartas |
      | search=vege     |
      | search=zzz      |

  # ID: TC-API-RF03-03-005
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF03-03-005 @CA-05 @negativo @api @regresion @riesgo-medio
  Escenario: Devolver una lista vacía si la búsqueda no coincide
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/items?search=zzz
      # Datos de entrada: search zzz
    # Resultado esperado
    Entonces la respuesta es 200, "items" es [] y "total_results" 0

  # ID: TC-API-RF03-03-006
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF03-03-006 @CA-06 @CA-12 @negativo @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar la categoría inválida <category>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/items?category=<category>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces la respuesta es 422 con el formato de FastAPI e indica "category"

    # Datos de entrada
    Ejemplos:
      | category |
      | Monedas  |
      | figuras  |
      | FIGURAS  |
      | Comics   |

  # ID: TC-API-RF03-03-007
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF03-03-007 @CA-07 @happy-path @api @regresion @riesgo-medio
  Esquema del escenario: Buscar <texto> sin distinguir tildes ni la ñ
    # Precondiciones
    Dado que "ana_01" tiene además "Muñeco" (Otros) y "Nino" (Otros)
    # Pasos
    Cuando se envía GET /api/items?search=<texto>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces "items" contiene "<nombre>"

    # Datos de entrada
    Ejemplos:
      | texto  | nombre     |
      | goku   | Gokú Ultra |
      | Gokú   | Goku SSJ   |
      | muneco | Muñeco     |
      | MUÑECO | Muñeco     |
      | niño   | Nino       |

  # ID: TC-API-RF03-03-008
  # Tipo: Límite
  # Técnica: Predicción de errores
  @TC-API-RF03-03-008 @CA-08 @edge-case @api @regresion @riesgo-medio
  Escenario: Recortar los espacios de los extremos de la búsqueda
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/items?search=%20%20vege%20%20
      # Datos de entrada: search con dos espacios a cada lado
    # Resultado esperado
    Entonces "items" contiene solo "Vegeta"

  # ID: TC-API-RF03-03-009
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF03-03-009 @CA-09 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: No filtrar con el parámetro vacío <parametro>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/items?<parametro>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces la respuesta es 200 y "total_results" es 3

    # Datos de entrada
    Ejemplos:
      | parametro        |
      | search=          |
      | search=%20%20%20 |
      | category=        |

  # ID: TC-API-RF03-03-010
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF03-03-010 @CA-10 @negativo @api @regresion @riesgo-alto
  Esquema del escenario: Buscar el comodín <texto> como texto sin coincidencias
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/items?search=<texto>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces la respuesta es 200 y "items" es []

    # Datos de entrada
    Ejemplos:
      | texto |
      | %25   |
      | _     |

  # ID: TC-API-RF03-03-011
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF03-03-011 @CA-11 @happy-path @api @regresion @riesgo-medio
  Escenario: Contar en total_results solo los ítems filtrados
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/items?category=Figuras
      # Datos de entrada: category Figuras
    # Resultado esperado
    Entonces "total_results" es 2

  # ID: TC-API-RF03-03-012
  # Tipo: Positivo
  # Técnica: Predicción de errores
  @TC-API-RF03-03-012 @CA-10 @happy-path @api @regresion @riesgo-medio
  Esquema del escenario: Encontrar los nombres que contienen el carácter <texto>
    # Precondiciones
    Dado que "ana_01" tiene además "100% Original", "Set_A", "C:\Retro", "O'Neil" y 'Taza "Pop"'
    # Pasos
    Cuando se envía GET /api/items con search igual a <texto>
      # Datos de entrada: tabla Ejemplos (codificados en la URL)
    # Resultado esperado
    Entonces "items" contiene solo "<nombre>"

    # Datos de entrada
    Ejemplos:
      | texto | nombre        |
      | %     | 100% Original |
      | _     | Set_A         |
      | \\    | C:\\Retro     |
      | '     | O'Neil        |
      | "     | Taza "Pop"    |

  # ID: TC-API-RF03-03-013
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF03-03-013 @CA-10 @negativo @api @regresion @riesgo-alto
  Esquema del escenario: Tratar como texto la búsqueda hostil <texto>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/items con search igual a <texto>
      # Datos de entrada: tabla Ejemplos (codificados en la URL)
    # Resultado esperado
    Entonces la respuesta es 200 y "items" es []
    Y los 3 ítems siguen registrados

    # Datos de entrada
    Ejemplos:
      | texto                   |
      | ' OR '1'='1             |
      | '; DROP TABLE items; -- |
      | %00                     |

  # ID: TC-API-RF03-03-014
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF03-03-014 @CA-01 @CA-02 @negativo @api @smoke @riesgo-alto
  Esquema del escenario: No encontrar ítems de otro usuario al buscar o filtrar
    # Precondiciones
    Dado que "beto_02" tiene "Goku Dorado" (Figuras)
    # Pasos
    Cuando se envía GET /api/items?<consulta> con el token de "ana_01"
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces "items" no contiene "Goku Dorado"

    # Datos de entrada
    Ejemplos:
      | consulta                     |
      | search=dorado                |
      | category=Figuras             |
      | search=goku&category=Figuras |

  # ID: TC-API-RF03-03-015
  # Tipo: Límite
  # Técnica: Tabla de Decisión
  @TC-API-RF03-03-015 @CA-02 @CA-11 @edge-case @api @regresion @riesgo-medio
  Escenario: Paginar el resultado filtrado
    # Precondiciones
    Dado que "ana_01" tiene además 5 ítems numerados de la categoría "Figuras"
    # Pasos
    Cuando se envía GET /api/items?category=Figuras&limit=5&page=2
      # Datos de entrada: category Figuras, limit 5, page 2
    # Resultado esperado
    Entonces "items" contiene solo "Item 05" y "Vegeta"
    Y "total_results" es 7
