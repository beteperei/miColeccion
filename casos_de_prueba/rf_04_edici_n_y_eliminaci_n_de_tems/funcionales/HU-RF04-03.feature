# language: es
# En las tablas, las comillas dobles delimitan el valor y no se escriben: conservan los espacios; "" es un campo vacío.
# "Ítem base": el ítem 7 de "ana_01" con name "Goku", category "Figuras", description "Edición 1", cost_price 50.00, quantity 2, is_public false y una imagen PNG propia; se crea con POST /api/items.
# Los campos de edición usan los data-testid de RF-02. Las solicitudes y respuestas se observan en la red del navegador.
@RF04 @HU-RF04-03
Característica: Editar un ítem desde el dashboard

  Antecedentes:
    Dado que los datos se reiniciaron con POST /api/test/reset
    Y existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" tiene el ítem base
    Y "ana_01" inició sesión y está en "/dashboard"

  # ID: TC-RF04-03-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF04-03-001 @CA-01 @happy-path @ui @smoke @riesgo-medio
  Escenario: Mostrar el botón de edición en la tarjeta del ítem
    # Precondiciones
    Dado que "private-item-card-7" está visible
    # Pasos
    Cuando observa la tarjeta "private-item-card-7"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la tarjeta contiene "btn-edit-item-7"

  # ID: TC-RF04-03-002
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF04-03-002 @CA-02 @happy-path @ui @smoke @riesgo-medio
  Escenario: Abrir el formulario de edición con los datos actuales
    # Precondiciones
    Dado que el formulario de edición está cerrado
    # Pasos
    Cuando pulsa "btn-edit-item-7"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestra un modal con "item-name-input", "item-category-select", "item-desc-input", "item-price-input", "item-quantity-input", "item-public-toggle", "item-image-input", "item-save-btn" y "item-cancel-btn"
    Y "item-name-input" tiene "Goku", "item-category-select" muestra "Figuras" y "item-desc-input" tiene "Edición 1"
    Y "item-price-input" tiene "50.00", "item-quantity-input" tiene "2" y "item-public-toggle" está desactivado

  # ID: TC-RF04-03-003
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF04-03-003 @CA-03 @happy-path @ui @smoke @riesgo-alto
  Escenario: Guardar una edición y recalcular las métricas
    # Precondiciones
    Dado que el formulario de edición del ítem 7 está abierto con "btn-edit-item-7"
    Y "metric-total-items" muestra "2" y "metric-total-investment" muestra "S/ 100.00"
    # Pasos
    Cuando cambia "item-quantity-input" a "5" y pulsa "item-save-btn"
      # Datos de entrada: item-quantity-input "5"
    # Resultado esperado
    Entonces se envía una solicitud PUT /api/items/7 con la cabecera "Authorization: Bearer" y el token de la sesión
    Y la respuesta tiene el código 200
    Y el modal se cierra y "item-success-msg" muestra "Ítem guardado"
    Y "private-item-card-7" muestra la cantidad 5
    Y "metric-total-items" muestra "5" y "metric-total-investment" muestra "S/ 250.00" sin recargar la página

  # ID: TC-RF04-03-004
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF04-03-004 @CA-04 @happy-path @ui @regresion @riesgo-medio
  Escenario: Conservar la foto cuando no se elige imagen nueva
    # Precondiciones
    Dado que el formulario de edición del ítem 7 está abierto con "btn-edit-item-7"
    # Pasos
    Cuando cambia "item-name-input" a "Goku SSJ" y pulsa "item-save-btn"
      # Datos de entrada: item-name-input "Goku SSJ"; item-image-input sin archivo
    # Resultado esperado
    Entonces la solicitud PUT /api/items/7 no incluye el campo "image"
    Y "private-item-card-7" muestra el nombre "Goku SSJ"
    Y la "image_url" del ítem 7 es la misma que antes de editar

  # ID: TC-RF04-03-005
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF04-03-005 @CA-03 @happy-path @ui @regresion @riesgo-medio
  Escenario: Reemplazar la foto del ítem por una imagen válida
    # Precondiciones
    Dado que el formulario de edición del ítem 7 está abierto con "btn-edit-item-7"
    # Pasos
    Cuando elige en "item-image-input" un PNG de 5242880 bytes y pulsa "item-save-btn"
      # Datos de entrada: item-image-input PNG de 5242880 bytes
    # Resultado esperado
    Entonces la respuesta de PUT /api/items/7 tiene el código 200
    Y la "image_url" del ítem 7 es distinta de la anterior y tiene la forma "/static/<uuid>.png"

  # ID: TC-RF04-03-006
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF04-03-006 @CA-05 @happy-path @ui @regresion @riesgo-alto
  Esquema del escenario: Cambiar la privacidad del ítem a <resultado>
    # Precondiciones
    Dado que el ítem 7 tiene is_public <inicial>
    Y el formulario de edición del ítem 7 está abierto con "btn-edit-item-7"
    # Pasos
    Cuando pulsa "item-public-toggle" y "item-save-btn"
    # Resultado esperado
    Entonces la etiqueta de "private-item-card-7" es "<etiqueta>"

    # Datos de entrada
    Ejemplos:
      | inicial | resultado | etiqueta |
      | false   | público   | Público  |
      | true    | privado   | Privado  |

  # ID: TC-RF04-03-007
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF04-03-007 @CA-06 @negativo @ui @regresion @riesgo-medio
  Esquema del escenario: Descartar al instante el archivo <archivo>
    # Precondiciones
    Dado que el formulario de edición del ítem 7 está abierto con "btn-edit-item-7"
    # Pasos
    Cuando elige en "item-image-input" el archivo "<archivo>"
    # Resultado esperado
    Entonces el archivo se descarta y "item-image-input" queda vacío
    Y "item-error-msg" muestra "<mensaje>"
    Y no se envía ninguna solicitud

    # Datos de entrada
    Ejemplos:
      | archivo                       | mensaje                            |
      | foto.gif                      | Formato de imagen no soportado     |
      | foto.PNG de 5242881 bytes     | La imagen supera el máximo de 5 MB |

  # ID: TC-RF04-03-008
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF04-03-008 @CA-07 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Mostrar el error de validación del campo <campo>
    # Precondiciones
    Dado que el formulario de edición del ítem 7 está abierto con "btn-edit-item-7"
    # Pasos
    Cuando escribe "<valor>" en "<testid>" y pulsa "item-save-btn"
    # Resultado esperado
    Entonces la respuesta de PUT /api/items/7 tiene el código 422
    Y "item-error-msg" muestra "Revisa el campo <campo>"
    Y el modal sigue abierto y conserva lo escrito
    Y el ítem 7 conserva sus valores en el servidor

    # Datos de entrada
    Ejemplos:
      | testid              | valor | campo    |
      | item-price-input    | -1    | precio   |
      | item-name-input     | a     | nombre   |
      | item-quantity-input | 10000 | cantidad |
      | item-quantity-input | -1    | cantidad |
      | item-quantity-input | 1.5   | cantidad |
      | item-quantity-input | ""    | cantidad |

  # ID: TC-RF04-03-009
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF04-03-009 @CA-03 @edge-case @ui @regresion @riesgo-medio
  Esquema del escenario: Guardar la cantidad límite <cantidad>
    # Precondiciones
    Dado que el formulario de edición del ítem 7 está abierto con "btn-edit-item-7"
    # Pasos
    Cuando escribe "<cantidad>" en "item-quantity-input" y pulsa "item-save-btn"
    # Resultado esperado
    Entonces la respuesta de PUT /api/items/7 tiene el código 200
    Y "private-item-card-7" muestra la cantidad <cantidad>

    # Datos de entrada
    Ejemplos:
      | cantidad |
      | 1        |
      | 9999     |

  # ID: TC-RF04-03-010
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF04-03-010 @CA-08 @edge-case @ui @smoke @riesgo-alto
  Escenario: Pedir confirmación de borrado al guardar cantidad 0
    # Precondiciones
    Dado que el formulario de edición del ítem 7 está abierto con "btn-edit-item-7"
    # Pasos
    Cuando escribe "0" en "item-quantity-input" y pulsa "item-save-btn"
      # Datos de entrada: item-quantity-input "0"
    # Resultado esperado
    Entonces se muestra "confirm-delete-modal" con el texto "¿Eliminar este ítem? Esta acción no se puede deshacer"
    Y no se envía ninguna solicitud DELETE ni PUT

  # ID: TC-RF04-03-011
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF04-03-011 @CA-09 @happy-path @ui @smoke @riesgo-alto
  Escenario: Eliminar el ítem al confirmar la cantidad 0
    # Precondiciones
    Dado que guardó el formulario de edición del ítem 7 con cantidad "0" y "confirm-delete-modal" está abierto
    # Pasos
    Cuando pulsa "btn-confirm-delete"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se envía DELETE /api/items/7 y no se envía PUT /api/items/7
    Y "private-item-card-7" desaparece del dashboard
    Y GET /api/items ya no incluye el ítem 7

  # ID: TC-RF04-03-012
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-RF04-03-012 @CA-10 @CA-11 @negativo @ui @smoke @riesgo-alto
  Escenario: Cancelar el borrado por cantidad 0 sin cambiar el ítem
    # Precondiciones
    Dado que guardó el formulario de edición del ítem 7 con cantidad "0" y "confirm-delete-modal" está abierto
    # Pasos
    Cuando pulsa "btn-cancel-delete"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "confirm-delete-modal" se cierra y no se envía ninguna solicitud
    Y el formulario de edición sigue abierto con "item-quantity-input" en "0"
    Y el ítem 7 conserva name "Goku", quantity 2 y cost_price 50.00 en el servidor

  # ID: TC-RF04-03-013
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-RF04-03-013 @CA-12 @negativo @ui @regresion @riesgo-medio
  Escenario: Cancelar la edición sin guardar
    # Precondiciones
    Dado que el formulario de edición del ítem 7 está abierto con "btn-edit-item-7" y cambió "item-name-input" a "Otro nombre"
    # Pasos
    Cuando pulsa "item-cancel-btn"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces el modal se cierra y no se envía ninguna solicitud
    Y "private-item-card-7" sigue mostrando el nombre "Goku"

  # ID: TC-RF04-03-014
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF04-03-014 @CA-13 @negativo @ui @regresion @riesgo-medio
  Escenario: Enviar una sola solicitud ante un doble clic en guardar
    # Precondiciones
    Dado que el formulario de edición del ítem 7 está abierto con "btn-edit-item-7" y cambió "item-quantity-input" a "5"
    Y la respuesta de PUT /api/items/7 se retrasa 3 segundos
    # Pasos
    Cuando pulsa dos veces seguidas "item-save-btn"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "item-save-btn" queda deshabilitado hasta recibir la respuesta
    Y se envía una sola solicitud PUT /api/items/7

  # ID: TC-RF04-03-015
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF04-03-015 @CA-14 @negativo @ui @regresion @riesgo-alto
  Escenario: Redirigir a /login cuando el token venció al guardar
    # Precondiciones
    Dado que el formulario de edición del ítem 7 está abierto con "btn-edit-item-7"
    Y el token de la sesión venció
    # Pasos
    Cuando pulsa "item-save-btn"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de PUT /api/items/7 tiene el código 401
    Y la clave "access_token" se borra de localStorage
    Y se muestra la ruta "/login"

  # ID: TC-RF04-03-016
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF04-03-016 @CA-15 @negativo @ui @regresion @riesgo-medio
  Esquema del escenario: Mostrar el error genérico ante <falla> al guardar
    # Precondiciones
    Dado que el formulario de edición del ítem 7 está abierto con "btn-edit-item-7" y cambió "item-name-input" a "Goku SSJ"
    Y la red del navegador simula <falla>
    # Pasos
    Cuando pulsa "item-save-btn"
    # Resultado esperado
    Entonces "item-error-msg" muestra "No se pudo completar la solicitud. Inténtalo de nuevo"
    Y el modal sigue abierto y "item-name-input" conserva "Goku SSJ"

    # Datos de entrada
    Ejemplos:
      | falla                        |
      | una respuesta 500            |
      | la ausencia de conexión      |

  # ID: TC-RF04-03-017
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF04-03-017 @CA-16 @happy-path @ui @regresion @riesgo-medio
  Escenario: Conservar búsqueda, categoría, tamaño y página tras editar
    # Precondiciones
    Dado que "ana_01" tiene 12 ítems de la categoría "Figuras" con nombre que empieza por "Goku"
    Y en "/dashboard" tiene "filter-search-input" "goku", "filter-category-select" "Figuras", "page-size-select" 5 y la página 2
    Y el formulario de edición de un ítem de esa página está abierto
    # Pasos
    Cuando cambia "item-desc-input" a "Nueva" y pulsa "item-save-btn"
      # Datos de entrada: item-desc-input "Nueva"
    # Resultado esperado
    Entonces "filter-search-input" sigue en "goku", "filter-category-select" en "Figuras" y "page-size-select" en 5
    Y "pagination-info" muestra "Página 2 de 3"

  # ID: TC-RF04-03-018
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-RF04-03-018 @CA-17 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Mostrar el detail recibido cuando la API responde <codigo> al guardar
    # Precondiciones
    Dado que el formulario de edición del ítem 7 está abierto con "btn-edit-item-7"
    Y <condicion>
    # Pasos
    Cuando pulsa "item-save-btn"
    # Resultado esperado
    Entonces "item-error-msg" muestra "<detalle>"
    Y el modal sigue abierto
    Y se recargan las métricas y la lista

    # Datos de entrada
    Ejemplos:
      | codigo | condicion                                                  | detalle                              |
      | 404    | el ítem 7 se eliminó con DELETE /api/items/7 desde la API   | Ítem no encontrado                   |
      | 403    | la red del navegador simula una respuesta 403 de PUT        | No tienes permiso sobre este ítem    |
