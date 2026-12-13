# language: es
# Los ítems de las precondiciones se crean con POST /api/items y el token del dueño. Salvo que se indique otra cosa:
# category "Figuras", cost_price "1.00", quantity "1", is_public "false", sin descripción ni imagen.
# "N ítems numerados" son "Item 01" a "Item N" (dos dígitos), por lo que su orden alfabético es el numérico.
# "Tarjetas" son los elementos "private-item-card-{id}". Las solicitudes a GET /api/items se observan en la red del navegador.
@RF03 @HU-RF03-02
Característica: Calcular las métricas del inventario

  Antecedentes:
    Dado que los datos se reiniciaron con POST /api/test/reset
    Y existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" tiene una sesión iniciada

  # ID: TC-RF03-02-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF03-02-001 @CA-01 @happy-path @ui @smoke @riesgo-alto
  Escenario: Calcular el total de piezas y la inversión con cantidades mayores que 1
    # Precondiciones
    Dado que "ana_01" tiene un ítem con cost_price "45.50" y quantity "3", y otro con cost_price "10.00" y quantity "2"
    # Pasos
    Cuando abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "metric-total-items" muestra "5"
    Y "metric-total-investment" muestra "S/ 156.50"

  # ID: TC-RF03-02-002
  # Tipo: Positivo
  # Técnica: Predicción de errores
  @TC-RF03-02-002 @CA-02 @happy-path @ui @regresion @riesgo-alto
  Escenario: Sumar importes decimales sin error de redondeo
    # Precondiciones
    Dado que "ana_01" tiene un ítem con cost_price "0.10" y otro con cost_price "0.20"
    # Pasos
    Cuando abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "metric-total-investment" muestra "S/ 0.30"
    Y la respuesta de GET /api/items tiene "metrics.total_investment" 0.3

  # ID: TC-RF03-02-003
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF03-02-003 @CA-03 @edge-case @ui @regresion @riesgo-medio
  Escenario: Mostrar las métricas en cero sin ítems
    # Precondiciones
    Dado que "ana_01" no tiene ítems
    # Pasos
    Cuando abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "metric-total-items" muestra "0"
    Y "metric-total-investment" muestra "S/ 0.00"

  # ID: TC-RF03-02-004
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF03-02-004 @CA-04 @negativo @ui @smoke @riesgo-alto
  Escenario: Excluir de las métricas los ítems de otro usuario
    # Precondiciones
    Dado que "ana_01" tiene 1 ítem con cost_price "5.00"
    Y que "beto_02" tiene un ítem con cost_price "100.00" y quantity "4"
    # Pasos
    Cuando abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "metric-total-items" muestra "1"
    Y "metric-total-investment" muestra "S/ 5.00"

  # ID: TC-RF03-02-005
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF03-02-005 @CA-05 @happy-path @ui @regresion @riesgo-alto
  Escenario: Conservar las métricas al cambiar de página
    # Precondiciones
    Dado que "ana_01" tiene 12 ítems numerados
    Y abrió "/dashboard", donde "metric-total-items" muestra "12" y "metric-total-investment" muestra "S/ 12.00"
    # Pasos
    Cuando pulsa "btn-next-page"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "metric-total-items" muestra "12"
    Y "metric-total-investment" muestra "S/ 12.00"

  # ID: TC-RF03-02-006
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF03-02-006 @CA-01 @edge-case @ui @regresion @riesgo-medio
  Esquema del escenario: Mostrar la inversión con el precio y la cantidad indicados
    # Precondiciones
    Dado que "ana_01" tiene un solo ítem con cost_price "<precio>" y quantity "<cantidad>"
    # Pasos
    Cuando abre "/dashboard"
    # Resultado esperado
    Entonces "metric-total-items" muestra "<cantidad>"
    Y "metric-total-investment" muestra "<inversion>"

    # Datos de entrada
    Ejemplos:
      | precio      | cantidad | inversion             |
      | 0.00        | 1        | S/ 0.00               |
      | 999.99      | 1        | S/ 999.99             |
      | 1000.00     | 1        | S/ 1,000.00           |
      | 99999999.99 | 9999     | S/ 999,899,999,900.01 |
