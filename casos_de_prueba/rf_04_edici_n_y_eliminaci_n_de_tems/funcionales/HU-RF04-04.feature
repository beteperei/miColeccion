# language: es
# "Ítem base": el ítem 7 de "ana_01" con name "Goku", category "Figuras", cost_price 50.00, quantity 2, is_public false; se crea con POST /api/items.
# Las solicitudes y respuestas se observan en la red del navegador.
@RF04 @HU-RF04-04
Característica: Eliminar un ítem desde el dashboard con confirmación

  Antecedentes:
    Dado que los datos se reiniciaron con POST /api/test/reset
    Y existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" tiene el ítem base
    Y "ana_01" inició sesión y está en "/dashboard"

  # ID: TC-RF04-04-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF04-04-001 @CA-01 @happy-path @ui @smoke @riesgo-medio
  Escenario: Mostrar el botón de eliminar en la tarjeta del ítem
    # Precondiciones
    Dado que "private-item-card-7" está visible
    # Pasos
    Cuando observa la tarjeta "private-item-card-7"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la tarjeta contiene "btn-delete-item-7"

  # ID: TC-RF04-04-002
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF04-04-002 @CA-02 @happy-path @ui @smoke @riesgo-alto
  Escenario: Abrir el modal de confirmación sin borrar todavía
    # Precondiciones
    Dado que "confirm-delete-modal" no está visible
    # Pasos
    Cuando pulsa "btn-delete-item-7"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestra "confirm-delete-modal" con el texto "¿Eliminar este ítem? Esta acción no se puede deshacer", "btn-confirm-delete" y "btn-cancel-delete"
    Y no se envía ninguna solicitud DELETE
    Y "private-item-card-7" sigue en el dashboard

  # ID: TC-RF04-04-003
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF04-04-003 @CA-03 @happy-path @ui @smoke @riesgo-alto
  Escenario: Eliminar el ítem al confirmar y actualizar las métricas
    # Precondiciones
    Dado que "ana_01" tiene además un ítem con quantity 1 y cost_price 10.00
    Y "confirm-delete-modal" está abierto con "btn-delete-item-7"
    # Pasos
    Cuando pulsa "btn-confirm-delete"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se envía DELETE /api/items/7 con la cabecera "Authorization: Bearer" y el token de la sesión
    Y la respuesta tiene el código 204
    Y el modal se cierra y "private-item-card-7" desaparece del dashboard
    Y "metric-total-items" muestra "1" y "metric-total-investment" muestra "S/ 10.00" sin recargar la página

  # ID: TC-RF04-04-004
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-RF04-04-004 @CA-04 @negativo @ui @smoke @riesgo-alto
  Escenario: Cancelar la eliminación conserva el ítem
    # Precondiciones
    Dado que "confirm-delete-modal" está abierto con "btn-delete-item-7"
    # Pasos
    Cuando pulsa "btn-cancel-delete"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces el modal se cierra y no se envía ninguna solicitud DELETE
    Y "private-item-card-7" sigue en el dashboard
    Y GET /api/items incluye el ítem 7

  # ID: TC-RF04-04-005
  # Tipo: Límite
  # Técnica: Transición de estados
  @TC-RF04-04-005 @CA-05 @edge-case @ui @regresion @riesgo-medio
  Escenario: Mostrar el estado vacío al eliminar el último ítem
    # Precondiciones
    Dado que el ítem 7 es el único ítem de "ana_01"
    Y "confirm-delete-modal" está abierto con "btn-delete-item-7"
    # Pasos
    Cuando pulsa "btn-confirm-delete"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "dashboard-empty-state" muestra "Aún no tienes ítems"
    Y "metric-total-items" muestra "0" y "metric-total-investment" muestra "S/ 0.00"

  # ID: TC-RF04-04-006
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF04-04-006 @CA-06 @negativo @ui @regresion @riesgo-alto
  Escenario: Redirigir a /login cuando el token venció al eliminar
    # Precondiciones
    Dado que "confirm-delete-modal" está abierto con "btn-delete-item-7"
    Y el token de la sesión venció
    # Pasos
    Cuando pulsa "btn-confirm-delete"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de DELETE /api/items/7 tiene el código 401
    Y la clave "access_token" se borra de localStorage
    Y se muestra la ruta "/login"

  # ID: TC-RF04-04-007
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF04-04-007 @CA-07 @negativo @ui @regresion @riesgo-medio
  Esquema del escenario: Conservar el ítem ante <falla> al eliminar
    # Precondiciones
    Dado que "confirm-delete-modal" está abierto con "btn-delete-item-7"
    Y la red del navegador simula <falla>
    # Pasos
    Cuando pulsa "btn-confirm-delete"
    # Resultado esperado
    Entonces "dashboard-error-msg" muestra "No se pudo completar la solicitud. Inténtalo de nuevo"
    Y el modal de borrado se cierra
    Y "private-item-card-7" sigue en el dashboard

    # Datos de entrada
    Ejemplos:
      | falla                   |
      | una respuesta 500       |
      | la ausencia de conexión |

  # ID: TC-RF04-04-008
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF04-04-008 @CA-08 @edge-case @ui @regresion @riesgo-medio
  Escenario: Retroceder a la página anterior al vaciar la última página
    # Precondiciones
    Dado que "ana_01" tiene 6 ítems en total y "page-size-select" está en 5
    Y está en la página 2, que tiene un solo ítem
    Y "confirm-delete-modal" está abierto con el botón de eliminar de ese ítem
    # Pasos
    Cuando pulsa "btn-confirm-delete"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestra la página 1 con 5 tarjetas
    Y "pagination-info" y "btn-next-page" no se muestran porque queda una sola página

  # ID: TC-RF04-04-009
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-RF04-04-009 @CA-09 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Mostrar el detail recibido cuando la API responde <codigo> al eliminar
    # Precondiciones
    Dado que "confirm-delete-modal" está abierto con "btn-delete-item-7"
    Y <condicion>
    # Pasos
    Cuando pulsa "btn-confirm-delete"
    # Resultado esperado
    Entonces "dashboard-error-msg" muestra "<detalle>"
    Y el modal de borrado se cierra
    Y se recargan las métricas y la lista

    # Datos de entrada
    Ejemplos:
      | codigo | condicion                                                     | detalle                           |
      | 404    | el ítem 7 se eliminó con DELETE /api/items/7 desde la API      | Ítem no encontrado                |
      | 403    | la red del navegador simula una respuesta 403 de DELETE        | No tienes permiso sobre este ítem |

  # ID: TC-RF04-04-010
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF04-04-010 @CA-10 @happy-path @ui @regresion @riesgo-medio
  Escenario: Conservar búsqueda, categoría y tamaño tras eliminar
    # Precondiciones
    Dado que "ana_01" tiene 12 ítems de la categoría "Figuras" con nombre que empieza por "Goku"
    Y en "/dashboard" tiene "filter-search-input" "goku", "filter-category-select" "Figuras", "page-size-select" 5 y la página 1
    Y "confirm-delete-modal" está abierto con el botón de eliminar del primer ítem
    # Pasos
    Cuando pulsa "btn-confirm-delete"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "filter-search-input" sigue en "goku", "filter-category-select" en "Figuras" y "page-size-select" en 5
    Y "pagination-info" muestra "Página 1 de 3"
    Y "metric-total-items" refleja todo el inventario sin el ítem eliminado
