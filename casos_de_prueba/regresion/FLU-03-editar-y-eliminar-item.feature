# language: es
# Módulos: RF-03, RF-04
@REGRESION @E2E @FLU-03
Característica: Editar y eliminar un ítem con métricas y listado actualizados

  # ID: TC-REG-FLU03-001
  # Criterios: HU-RF04-03 CA-03, CA-04; HU-RF04-04 CA-03, CA-05; HU-RF03-04 CA-08
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-REG-FLU03-001 @e2e @happy-path @regresion @riesgo-alto @RF-03 @RF-04 @CA-03 @CA-04 @CA-05
  Escenario: Editar la cantidad de un ítem y luego eliminarlo actualiza tarjeta y métricas
    # Precondiciones
    Dado que "ana_01" tiene una sesión iniciada en /dashboard y el ítem "Goku" con cantidad 2 y precio 50.00
    # Pasos
    Cuando pulsa "btn-edit-item-{id}" y cambia el nombre a "Goku SSJ" y la cantidad a 5
    Y pulsa "item-save-btn"
    Y pulsa "btn-delete-item-{id}"
    Y pulsa "btn-confirm-delete" en "confirm-delete-modal"
      # Datos de entrada
      | item-name-input     | Goku SSJ |
      | item-quantity-input | 5        |
    # Resultado esperado
    Entonces tras editar "item-success-msg" muestra "Ítem guardado", la tarjeta muestra "Goku SSJ", cantidad 5 y la misma foto
    Y "metric-total-items" muestra "5" y "metric-total-investment" muestra "S/ 250.00" sin recargar
    Y tras eliminar la tarjeta desaparece y "dashboard-empty-state" muestra "Aún no tienes ítems"
    Y "metric-total-items" muestra "0" y "metric-total-investment" muestra "S/ 0.00"

  # ID: TC-REG-FLU03-002
  # Criterios: HU-RF04-04 CA-02, CA-04
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-REG-FLU03-002 @e2e @negativo @regresion @riesgo-alto @RF-03 @RF-04 @CA-02 @CA-04
  Escenario: Cancelar la eliminación conserva el ítem y las métricas
    # Precondiciones
    Dado que "ana_01" tiene una sesión iniciada en /dashboard y el ítem "Goku" con cantidad 2 y precio 50.00
    # Pasos
    Cuando pulsa "btn-delete-item-{id}"
    Y pulsa "btn-cancel-delete"
    Y recarga /dashboard
    # Resultado esperado
    Entonces "confirm-delete-modal" mostró "¿Eliminar este ítem? Esta acción no se puede deshacer" y luego se cierra
    Y la tarjeta del ítem sigue en el dashboard, antes y después de recargar
    Y "metric-total-items" muestra "2" y "metric-total-investment" muestra "S/ 100.00"

  # ID: TC-REG-FLU03-003
  # Criterios: HU-RF04-03 CA-08, CA-09, CA-10, CA-11
  # Tipo: Límite
  # Técnica: Análisis de valores límite
  @TC-REG-FLU03-003 @e2e @edge-case @regresion @riesgo-alto @RF-03 @RF-04 @CA-08 @CA-09 @CA-10 @CA-11
  Escenario: Guardar cantidad 0 pide confirmación; cancelar conserva el ítem y confirmar lo elimina
    # Precondiciones
    Dado que "ana_01" tiene una sesión iniciada en /dashboard y el ítem "Goku" con cantidad 2 y precio 50.00
    # Pasos
    Cuando abre "btn-edit-item-{id}", pone "item-quantity-input" en "0" y pulsa "item-save-btn"
    Y pulsa "btn-cancel-delete"
    Y pulsa "item-save-btn" y luego "btn-confirm-delete"
    # Resultado esperado
    Entonces aparece "confirm-delete-modal" con "¿Eliminar este ítem? Esta acción no se puede deshacer" y todavía no se elimina nada
    Y tras cancelar el formulario sigue abierto con cantidad 0 y el ítem conserva cantidad 2 y "S/ 100.00" en el servidor
    Y tras confirmar la tarjeta desaparece, "dashboard-empty-state" muestra "Aún no tienes ítems" y las métricas muestran 0 y "S/ 0.00"

  # ID: TC-REG-FLU03-004
  # Criterios: HU-RF04-03 CA-16; HU-RF03-05 CA-02, CA-06
  # Tipo: Positivo
  # Técnica: Tabla de decisión
  @TC-REG-FLU03-004 @e2e @happy-path @regresion @riesgo-medio @RF-03 @RF-04 @CA-16 @CA-02 @CA-06
  Escenario: Editar con un filtro de categoría activo conserva el filtro y recalcula las métricas
    # Precondiciones
    Dado que "ana_01" tiene una sesión iniciada en /dashboard con el ítem "Goku" (Figuras, cantidad 2, precio 50.00) y el ítem "Vegeta" (Cartas, cantidad 1, precio 10.00)
    # Pasos
    Cuando elige "Cartas" en "filter-category-select"
    Y edita "Vegeta" cambiando la cantidad a 4
    # Resultado esperado
    Entonces el filtro "Cartas" sigue activo y solo se muestra la tarjeta de "Vegeta" con cantidad 4
    Y "metric-total-items" muestra "6" y "metric-total-investment" muestra "S/ 140.00"

  # ID: TC-REG-FLU03-005
  # Criterios: HU-RF04-04 CA-08; HU-RF03-04 CA-13, CA-14
  # Tipo: Límite
  # Técnica: Análisis de valores límite
  @TC-REG-FLU03-005 @e2e @edge-case @regresion @riesgo-medio @RF-03 @RF-04 @CA-08 @CA-13
  Escenario: Eliminar el único ítem de la página 2 vuelve a la página 1
    # Precondiciones
    Dado que "ana_01" tiene 11 ítems y está en la página 2 de /dashboard
    # Pasos
    Cuando pulsa "btn-delete-item-{id}" del único ítem de la página y confirma con "btn-confirm-delete"
    # Resultado esperado
    Entonces se muestra la página 1 con 10 tarjetas
    Y "pagination-info" y los controles de paginación no se muestran porque quedan 10 ítems
    Y "metric-total-items" muestra "10"
