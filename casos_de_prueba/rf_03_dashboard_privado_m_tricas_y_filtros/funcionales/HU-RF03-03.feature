# language: es
# Los ítems de las precondiciones se crean con POST /api/items y el token del dueño. Salvo que se indique otra cosa:
# category "Figuras", cost_price "1.00", quantity "1", is_public "false", sin descripción ni imagen.
# "N ítems numerados" son "Item 01" a "Item N" (dos dígitos), por lo que su orden alfabético es el numérico.
# "Tarjetas" son los elementos "private-item-card-{id}". Las solicitudes a GET /api/items se observan en la red del navegador.
@RF03 @HU-RF03-03
Característica: Filtrar y buscar ítems

  Antecedentes:
    Dado que los datos se reiniciaron con POST /api/test/reset
    Y existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" tiene una sesión iniciada

  # ID: TC-RF03-03-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF03-03-001 @CA-01 @CA-07 @happy-path @ui @smoke @riesgo-medio
  Esquema del escenario: Encontrar ítems por parte del nombre sin distinguir mayúsculas ni tildes
    # Precondiciones
    Dado que "ana_01" tiene "Goku SSJ" (Figuras), "Gokú Ultra" (Cartas), "Vegeta" (Figuras) y "Muñeco" (Otros)
    Y abrió "/dashboard", que muestra las 4 tarjetas
    # Pasos
    Cuando escribe "<texto>" en "filter-search-input"
    # Resultado esperado
    Entonces se muestran solo las tarjetas de <nombres>

    # Datos de entrada
    Ejemplos:
      | texto  | nombres                   |
      | gOkU   | "Goku SSJ" y "Gokú Ultra" |
      | Gokú   | "Goku SSJ" y "Gokú Ultra" |
      | ege    | "Vegeta"                  |
      | muneco | "Muñeco"                  |
      | MUÑ    | "Muñeco"                  |

  # ID: TC-RF03-03-002
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF03-03-002 @CA-02 @happy-path @ui @regresion @riesgo-medio
  Esquema del escenario: Filtrar por cada categoría con coincidencia exacta
    # Precondiciones
    Dado que "ana_01" tiene un ítem de cada categoría: "Figuras", "Cómics", "Cartas", "Videojuegos" y "Otros", nombrado como su categoría
    Y abrió "/dashboard", que muestra las 5 tarjetas
    # Pasos
    Cuando elige "<categoria>" en "filter-category-select"
    # Resultado esperado
    Entonces se muestra solo la tarjeta de "<categoria>"

    # Datos de entrada
    Ejemplos:
      | categoria   |
      | Figuras     |
      | Cómics      |
      | Cartas      |
      | Videojuegos |
      | Otros       |

  # ID: TC-RF03-03-003
  # Tipo: Positivo
  # Técnica: Tabla de Decisión
  @TC-RF03-03-003 @CA-03 @happy-path @ui @regresion @riesgo-medio
  Escenario: Combinar la búsqueda con la categoría
    # Precondiciones
    Dado que "ana_01" tiene "Goku SSJ" (Figuras), "Gokú Ultra" (Cartas), "Vegeta" (Figuras) y "Muñeco" (Otros)
    Y abrió "/dashboard" y eligió "Figuras" en "filter-category-select"
    # Pasos
    Cuando escribe "gok" en "filter-search-input"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestran solo las tarjetas de "Goku SSJ"

  # ID: TC-RF03-03-004
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF03-03-004 @CA-04 @happy-path @ui @regresion @riesgo-alto
  Escenario: Conservar las métricas al filtrar por categoría
    # Precondiciones
    Dado que "ana_01" tiene "Goku SSJ" (Figuras), "Gokú Ultra" (Cartas), "Vegeta" (Figuras) y "Muñeco" (Otros)
    Y abrió "/dashboard", que muestra las 4 tarjetas, con "metric-total-items" "4" y "metric-total-investment" "S/ 4.00"
    # Pasos
    Cuando elige "Cartas" en "filter-category-select"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestran solo las tarjetas de "Gokú Ultra"
    Y "metric-total-items" muestra "4" y "metric-total-investment" muestra "S/ 4.00"

  # ID: TC-RF03-03-005
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF03-03-005 @CA-05 @negativo @ui @regresion @riesgo-bajo
  Escenario: Informar que la búsqueda no tiene coincidencias
    # Precondiciones
    Dado que "ana_01" tiene "Goku SSJ" (Figuras), "Gokú Ultra" (Cartas), "Vegeta" (Figuras) y "Muñeco" (Otros)
    Y abrió "/dashboard", que muestra las 4 tarjetas
    # Pasos
    Cuando escribe "zzz" en "filter-search-input"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces no se muestra ninguna tarjeta
    Y la respuesta tiene el código 200 e "items" vacío
    Y "dashboard-no-results" muestra "No se encontraron ítems"

  # ID: TC-RF03-03-006
  # Tipo: Límite
  # Técnica: Predicción de errores
  @TC-RF03-03-006 @CA-08 @edge-case @ui @regresion @riesgo-bajo
  Escenario: Ignorar los espacios en los extremos de la búsqueda
    # Precondiciones
    Dado que "ana_01" tiene "Goku SSJ" (Figuras), "Gokú Ultra" (Cartas), "Vegeta" (Figuras) y "Muñeco" (Otros)
    Y abrió "/dashboard", que muestra las 4 tarjetas
    # Pasos
    Cuando escribe "  vege  " en "filter-search-input"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestran solo las tarjetas de "Vegeta"

  # ID: TC-RF03-03-007
  # Tipo: Límite
  # Técnica: EP
  @TC-RF03-03-007 @CA-09 @edge-case @ui @regresion @riesgo-bajo
  Esquema del escenario: Mostrar todo el inventario con una búsqueda sin texto
    # Precondiciones
    Dado que "ana_01" tiene "Goku SSJ" (Figuras), "Gokú Ultra" (Cartas), "Vegeta" (Figuras) y "Muñeco" (Otros)
    Y abrió "/dashboard" y buscó "vege", por lo que solo se muestra "Vegeta"
    # Pasos
    Cuando reemplaza el texto de "filter-search-input" por <texto>
    # Resultado esperado
    Entonces se muestran las 4 tarjetas

    # Datos de entrada
    Ejemplos:
      | texto                 |
      | "" (vacío)            |
      | "   " (solo espacios) |

  # ID: TC-RF03-03-008
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF03-03-008 @CA-10 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Buscar los comodines y las comillas como texto literal
    # Precondiciones
    Dado que "ana_01" tiene "Goku SSJ" (Figuras), "Gokú Ultra" (Cartas), "Vegeta" (Figuras) y "Muñeco" (Otros)
    Y abrió "/dashboard", que muestra las 4 tarjetas
    # Pasos
    Cuando escribe "<texto>" en "filter-search-input"
    # Resultado esperado
    Entonces no se muestra ninguna tarjeta
    Y la respuesta de GET /api/items tiene el código 200

    # Datos de entrada
    Ejemplos:
      | texto       |
      | %           |
      | _           |
      | ' OR '1'='1 |

  # ID: TC-RF03-03-009
  # Tipo: Positivo
  # Técnica: Predicción de errores
  @TC-RF03-03-009 @CA-10 @happy-path @ui @regresion @riesgo-medio
  Escenario: Encontrar un nombre que contiene comodines
    # Precondiciones
    Dado que "ana_01" tiene "Set 100%_new" y "Set 1000 new"
    Y abrió "/dashboard", que muestra las 2 tarjetas
    # Pasos
    Cuando escribe "100%_" en "filter-search-input"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestran solo las tarjetas de "Set 100%_new"

  # ID: TC-RF03-03-010
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF03-03-010 @CA-11 @edge-case @ui @regresion @riesgo-medio
  Escenario: Paginar según la cantidad de ítems filtrados
    # Precondiciones
    Dado que "ana_01" tiene 11 ítems de "Cartas" y 15 ítems de "Figuras"
    Y "ana_01" está en "/dashboard", con "Página 1 de 3"
    # Pasos
    Cuando elige "Cartas" en "filter-category-select"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de GET /api/items tiene "total_results" 11
    Y "pagination-info" muestra "Página 1 de 2"
