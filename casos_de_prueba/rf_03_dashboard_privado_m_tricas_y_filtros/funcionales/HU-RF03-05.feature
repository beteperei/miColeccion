# language: es
# Los ítems de las precondiciones se crean con POST /api/items y el token del dueño. Salvo que se indique otra cosa:
# category "Figuras", cost_price "1.00", quantity "1", is_public "false", sin descripción ni imagen.
# "N ítems numerados" son "Item 01" a "Item N" (dos dígitos), por lo que su orden alfabético es el numérico.
# "Tarjetas" son los elementos "private-item-card-{id}". Las solicitudes a GET /api/items se observan en la red del navegador.
@RF03 @HU-RF03-05
Característica: Filtrar y buscar desde el dashboard

  Antecedentes:
    Dado que los datos se reiniciaron con POST /api/test/reset
    Y existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" tiene una sesión iniciada

  # ID: TC-RF03-05-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF03-05-001 @CA-01 @happy-path @ui @smoke @riesgo-medio
  Escenario: Buscar un ítem desde el buscador
    # Precondiciones
    Dado que "ana_01" tiene "Goku SSJ" y "Vegeta"
    Y "ana_01" está en "/dashboard"
    # Pasos
    Cuando escribe "gok" en "filter-search-input"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestra la tarjeta de "Goku SSJ" y no la de "Vegeta"

  # ID: TC-RF03-05-002
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF03-05-002 @CA-02 @happy-path @ui @smoke @riesgo-medio
  Escenario: Quitar el filtro de categoría
    # Precondiciones
    Dado que "ana_01" tiene un ítem de "Figuras" y uno de "Cartas"
    Y "ana_01" está en "/dashboard" con "Cartas" elegido, por lo que muestra 1 tarjeta
    # Pasos
    Cuando elige "Todas las categorías" en "filter-category-select"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestran las 2 tarjetas

  # ID: TC-RF03-05-003
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF03-05-003 @CA-03 @negativo @ui @regresion @riesgo-bajo
  Escenario: Distinguir una búsqueda sin resultados de un inventario vacío
    # Precondiciones
    Dado que "ana_01" tiene el ítem "Vegeta"
    Y "ana_01" está en "/dashboard"
    # Pasos
    Cuando escribe "zzz" en "filter-search-input"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces no se muestra ninguna tarjeta
    Y "dashboard-no-results" muestra "No se encontraron ítems"
    Y no se muestra "dashboard-empty-state" ni los controles de paginación

  # ID: TC-RF03-05-004
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF03-05-004 @CA-04 @edge-case @ui @regresion @riesgo-medio
  Escenario: Enviar una sola búsqueda después de dejar de escribir
    # Precondiciones
    Dado que "ana_01" tiene el ítem "Goku SSJ"
    Y "ana_01" está en "/dashboard"
    # Pasos
    Cuando escribe "goku" en "filter-search-input" con 100 ms entre teclas
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se envía una sola solicitud GET /api/items con search "goku"
    Y la solicitud sale al menos 300 ms después de la última tecla

  # ID: TC-RF03-05-005
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF03-05-005 @CA-05 @happy-path @ui @regresion @riesgo-bajo
  Escenario: Mostrar las opciones del selector de categoría
    # Precondiciones
    Dado que "ana_01" tiene un ítem de "Figuras"
    # Pasos
    Cuando abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "filter-category-select" tiene seleccionado "Todas las categorías"
    Y sus opciones son exactamente "Todas las categorías", "Figuras", "Cómics", "Cartas", "Videojuegos" y "Otros"

  # ID: TC-RF03-05-006
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF03-05-006 @CA-06 @happy-path @ui @regresion @riesgo-alto
  Escenario: Conservar las métricas al buscar en pantalla
    # Precondiciones
    Dado que "ana_01" tiene "Goku SSJ" y "Vegeta"
    Y "ana_01" está en "/dashboard", con "metric-total-items" "2" y "metric-total-investment" "S/ 2.00"
    # Pasos
    Cuando escribe "zzz" en "filter-search-input"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "metric-total-items" muestra "2" y "metric-total-investment" muestra "S/ 2.00"

  # ID: TC-RF03-05-007
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF03-05-007 @CA-07 @happy-path @ui @regresion @riesgo-medio
  Esquema del escenario: Volver a la página 1 al buscar o filtrar
    # Precondiciones
    Dado que "ana_01" tiene 11 ítems de "Figuras" llamados de "Goku 01" a "Goku 11"
    Y "ana_01" está en "/dashboard" en la página 2, sin búsqueda ni categoría
    # Pasos
    Cuando aplica "<valor>" en "<control>"
    # Resultado esperado
    Entonces la solicitud GET /api/items pide page 1
    Y "pagination-info" muestra "Página 1 de 2"

    # Datos de entrada
    Ejemplos:
      | control                | valor   |
      | filter-search-input    | goku    |
      | filter-category-select | Figuras |

  # ID: TC-RF03-05-008
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF03-05-008 @CA-08 @happy-path @ui @regresion @riesgo-medio
  Escenario: Conservar filtro y página al registrar un ítem
    # Precondiciones
    Dado que "ana_01" tiene 11 ítems de "Cartas"
    Y "ana_01" está en "/dashboard" con "Cartas" elegido y en la página 2
    Y completó el formulario de registro con "Goku SSJ", "Figuras" y precio "1.00"
    # Pasos
    Cuando pulsa "item-save-btn"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "filter-category-select" conserva "Cartas"
    Y "pagination-info" muestra "Página 2 de 2" y no aparece la tarjeta de "Goku SSJ"
    Y "metric-total-items" muestra "12"

  # ID: TC-RF03-05-009
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF03-05-009 @CA-02 @happy-path @ui @smoke @riesgo-medio
  Escenario: Filtrar las tarjetas con el selector de categoría
    # Precondiciones
    Dado que "ana_01" tiene un ítem de "Figuras" y uno de "Cartas"
    Y "ana_01" está en "/dashboard"
    # Pasos
    Cuando elige "Cartas" en "filter-category-select"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestra solo la tarjeta del ítem de "Cartas"
