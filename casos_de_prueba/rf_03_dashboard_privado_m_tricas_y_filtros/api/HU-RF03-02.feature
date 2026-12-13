# language: es
# Los ítems se crean con POST /api/items. Salvo que se indique otra cosa: category "Figuras", cost_price "1.00", quantity "1", is_public "false".
# "N ítems numerados" son "Item 01" a "Item N" (dos dígitos): su orden alfabético es el numérico.
@RF03 @HU-RF03-02
Característica: Calcular las métricas del inventario

  Antecedentes:
    Dado que los datos se reiniciaron
    Y existe el usuario "ana_01" y tiene un token válido

  # ID: TC-API-RF03-02-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF03-02-001 @CA-01 @happy-path @api @smoke @riesgo-alto
  Escenario: Calcular el total de piezas y la inversión
    # Precondiciones
    Dado que "ana_01" tiene un ítem con cost_price "45.50" y quantity "3" y otro con cost_price "10.00" y quantity "2"
    # Pasos
    Cuando se envía GET /api/items
      # Datos de entrada: token de "ana_01"
    # Resultado esperado
    Entonces "metrics.total_items" es 5
    Y "metrics.total_investment" es 156.50

  # ID: TC-API-RF03-02-002
  # Tipo: Límite
  # Técnica: Predicción de errores
  @TC-API-RF03-02-002 @CA-02 @edge-case @api @regresion @riesgo-alto
  Escenario: Sumar montos decimales de forma exacta
    # Precondiciones
    Dado que "ana_01" tiene un ítem con cost_price "0.10" y otro con cost_price "0.20"
    # Pasos
    Cuando se envía GET /api/items
      # Datos de entrada: token de "ana_01"
    # Resultado esperado
    Entonces "metrics.total_investment" es exactamente 0.30

  # ID: TC-API-RF03-02-003
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF03-02-003 @CA-03 @edge-case @api @regresion @riesgo-medio
  Escenario: Devolver métricas en cero con el inventario vacío
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía GET /api/items
      # Datos de entrada: token de "ana_01"
    # Resultado esperado
    Entonces "metrics.total_items" es 0 y "metrics.total_investment" es 0

  # ID: TC-API-RF03-02-004
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF03-02-004 @CA-04 @negativo @api @smoke @riesgo-alto
  Escenario: Excluir de las métricas los ítems de otros usuarios
    # Precondiciones
    Dado que "ana_01" tiene 1 ítem con quantity "1" y cost_price "5.00"
    Y que "beto_02" tiene un ítem con quantity "7" y cost_price "100.00"
    # Pasos
    Cuando se envía GET /api/items con el token de "ana_01"
      # Datos de entrada: token de "ana_01"
    # Resultado esperado
    Entonces "metrics.total_items" es 1 y "metrics.total_investment" es 5.00

  # ID: TC-API-RF03-02-005
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF03-02-005 @CA-05 @happy-path @api @regresion @riesgo-medio
  Esquema del escenario: Mantener las métricas al paginar con <consulta>
    # Precondiciones
    Dado que "ana_01" tiene 12 ítems numerados
    # Pasos
    Cuando se envía GET /api/items?<consulta>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces "metrics.total_items" es 12 y "metrics.total_investment" es 12.00

    # Datos de entrada
    Ejemplos:
      | consulta        |
      | page=2&limit=5  |
      | page=99&limit=5 |

  # ID: TC-API-RF03-02-006
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF03-02-006 @CA-01 @CA-02 @edge-case @api @regresion @riesgo-medio
  Escenario: Sumar de forma exacta los montos y cantidades máximos
    # Precondiciones
    Dado que "ana_01" tiene dos ítems con cost_price "99999999.99" y quantity "9999"
    # Pasos
    Cuando se envía GET /api/items
      # Datos de entrada: token de "ana_01"
    # Resultado esperado
    Entonces "metrics.total_items" es 19998
    Y "metrics.total_investment" es 1999799999800.02
