# language: es
# Los ítems de las precondiciones se crean con POST /api/items y el token del dueño. Salvo que se indique otra cosa:
# category "Figuras", cost_price "1.00", quantity "1", is_public "false", sin descripción ni imagen.
# "N ítems numerados" son "Item 01" a "Item N" (dos dígitos), por lo que su orden alfabético es el numérico.
# "Tarjetas" son los elementos "private-item-card-{id}". Las solicitudes a GET /api/items se observan en la red del navegador.
@RF03 @HU-RF03-04
Característica: Ver el inventario en el dashboard

  Antecedentes:
    Dado que los datos se reiniciaron con POST /api/test/reset
    Y existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" tiene una sesión iniciada

  # ID: TC-RF03-04-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF03-04-001 @CA-01 @happy-path @ui @smoke @riesgo-alto
  Escenario: Mostrar métricas y una tarjeta por cada ítem
    # Precondiciones
    Dado que "ana_01" tiene un ítem público y un ítem privado
    # Pasos
    Cuando abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "metric-total-items" muestra "2" y "metric-total-investment" muestra "S/ 2.00"
    Y existe una tarjeta "private-item-card-{id}" por cada uno de los 2 ítems, con su "id"

  # ID: TC-RF03-04-002
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-RF03-04-002 @CA-02 @negativo @ui @smoke @riesgo-alto
  Escenario: Redirigir al login sin sesión
    # Precondiciones
    Dado que no existe la clave "access_token" en localStorage
    # Pasos
    Cuando se abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces el navegador muestra "/login"
    Y no se envía ninguna solicitud GET /api/items

  # ID: TC-RF03-04-003
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF03-04-003 @CA-03 @happy-path @ui @smoke @riesgo-medio
  Escenario: Abrir la vitrina del usuario en la misma pestaña
    # Precondiciones
    Dado "ana_01" está en "/dashboard"
    # Pasos
    Cuando pulsa "btn-view-showcase"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces el navegador muestra "/showcase/ana_01"
    Y no se abre otra pestaña

  # ID: TC-RF03-04-004
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF03-04-004 @CA-04 @happy-path @ui @smoke @riesgo-alto
  Escenario: Actualizar tarjetas y métricas al registrar un ítem
    # Precondiciones
    Dado "ana_01" está en "/dashboard" sin ítems
    Y abrió el formulario con "btn-open-create-modal" y completó "Goku SSJ", "Figuras", precio "45.50" y cantidad "2"
    # Pasos
    Cuando pulsa "item-save-btn"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces aparece la tarjeta de "Goku SSJ" sin recargar la página
    Y "metric-total-items" muestra "2" y "metric-total-investment" muestra "S/ 91.00"
    Y no se muestra "dashboard-empty-state"

  # ID: TC-RF03-04-005
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF03-04-005 @CA-05 @happy-path @ui @regresion @riesgo-medio
  Esquema del escenario: Mostrar el dashboard sin desbordamiento ni tarjetas solapadas
    # Precondiciones
    Dado que "ana_01" tiene 11 ítems, uno de ellos con un name de 100 letras "A" sin espacios, cost_price "99999999.99" y quantity "9999"
    Y que el navegador Chromium mide <resolucion>
    # Pasos
    Cuando abre "/dashboard"
    # Resultado esperado
    Entonces el ancho de desplazamiento del documento no supera el ancho de la ventana
    Y los rectángulos de las tarjetas no se superponen entre sí

    # Datos de entrada
    Ejemplos:
      | resolucion |
      | 1920x1080  |
      | 375x812    |

  # ID: TC-RF03-04-006
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF03-04-006 @CA-05 @happy-path @ui @regresion @riesgo-medio
  Esquema del escenario: Mostrar el modal de registro sin desbordamiento
    # Precondiciones
    Dado que el navegador Chromium mide <resolucion>
    Y "ana_01" está en "/dashboard" con 11 ítems
    # Pasos
    Cuando pulsa "btn-open-create-modal"
    # Resultado esperado
    Entonces el ancho de desplazamiento del documento no supera el ancho de la ventana
    Y el modal queda dentro del ancho de la ventana
    Y "item-save-btn" y "item-cancel-btn" se pueden alcanzar con desplazamiento vertical

    # Datos de entrada
    Ejemplos:
      | resolucion |
      | 1920x1080  |
      | 375x812    |

  # ID: TC-RF03-04-007
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF03-04-007 @CA-06 @happy-path @ui @smoke @riesgo-medio
  Escenario: Mostrar los datos principales en la tarjeta
    # Precondiciones
    Dado que "ana_01" tiene el ítem "Goku SSJ" de "Figuras", público, con quantity "3", cost_price "1234.50", description "Edición limitada" e imagen "foto.png"
    # Pasos
    Cuando abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la tarjeta muestra la foto subida, "Goku SSJ", "Figuras", la cantidad "3", "S/ 1,234.50" y "Público"
    Y la tarjeta no muestra "Edición limitada"
    Y "metric-total-investment" muestra "S/ 3,703.50"

  # ID: TC-RF03-04-008
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF03-04-008 @CA-07 @happy-path @ui @regresion @riesgo-alto
  Escenario: Identificar un ítem privado sin fotografía
    # Precondiciones
    Dado que "ana_01" tiene el ítem privado "Vegeta" sin imagen
    # Pasos
    Cuando abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la tarjeta muestra "Privado"
    Y su imagen es "/static/placeholder.png" y se ve cargada

  # ID: TC-RF03-04-009
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF03-04-009 @CA-06 @negativo @ui @regresion @riesgo-alto
  Escenario: Mostrar como texto un nombre con código HTML
    # Precondiciones
    Dado que "ana_01" tiene el ítem "<img src=x onerror=alert(1)>"
    # Pasos
    Cuando abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la tarjeta muestra el texto "<img src=x onerror=alert(1)>"
    Y no se abre ningún diálogo del navegador

  # ID: TC-RF03-04-010
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF03-04-010 @CA-08 @edge-case @ui @regresion @riesgo-medio
  Escenario: Mostrar el mensaje de inventario vacío
    # Precondiciones
    Dado que "ana_01" no tiene ítems
    # Pasos
    Cuando abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "dashboard-empty-state" muestra "Aún no tienes ítems"
    Y las métricas muestran "0" y "S/ 0.00"
    Y no se muestra "dashboard-no-results"

  # ID: TC-RF03-04-011
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF03-04-011 @CA-09 @happy-path @ui @regresion @riesgo-bajo
  Escenario: Mostrar el indicador de carga mientras llega la respuesta
    # Precondiciones
    Dado que la respuesta de GET /api/items se retiene 3 segundos
    # Pasos
    Cuando se abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestra "Cargando..." mientras la respuesta no llega
    Y "Cargando..." desaparece al recibirla

  # ID: TC-RF03-04-012
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF03-04-012 @CA-10 @negativo @ui @regresion @riesgo-medio
  Esquema del escenario: Informar un fallo al cargar el inventario
    # Precondiciones
    Dado que la solicitud GET /api/items <fallo>
    # Pasos
    Cuando se abre "/dashboard"
    # Resultado esperado
    Entonces "dashboard-error-msg" muestra "No se pudo completar la solicitud. Inténtalo de nuevo"
    Y el navegador sigue en "/dashboard"

    # Datos de entrada
    Ejemplos:
      | fallo                       |
      | responde con el código 500  |
      | falla por falta de conexión |

  # ID: TC-RF03-04-013
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-RF03-04-013 @CA-11 @negativo @ui @regresion @riesgo-alto
  Escenario: Cerrar la sesión cuando la API responde 401
    # Precondiciones
    Dado que la solicitud GET /api/items responde 401 con {"detail": "No autenticado"}
    # Pasos
    Cuando se abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la clave "access_token" se borra de localStorage
    Y el navegador muestra "/login"

  # ID: TC-RF03-04-014
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF03-04-014 @CA-12 @edge-case @ui @regresion @riesgo-medio
  Esquema del escenario: Mostrar los controles de paginación solo con 2 o más páginas
    # Precondiciones
    Dado que "ana_01" tiene <items> ítems numerados
    # Pasos
    Cuando abre "/dashboard"
    # Resultado esperado
    Entonces "btn-prev-page", "btn-next-page" y "pagination-info" <visibilidad>
    Y "page-size-select" se muestra con el valor "10"

    # Datos de entrada
    Ejemplos:
      | items | visibilidad    |
      | 1     | no se muestran |
      | 10    | no se muestran |
      | 11    | se muestran    |

  # ID: TC-RF03-04-015
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF03-04-015 @CA-13 @happy-path @ui @smoke @riesgo-medio
  Escenario: Avanzar a la última página
    # Precondiciones
    Dado que "ana_01" tiene 11 ítems numerados
    Y "ana_01" está en "/dashboard" en la página 1, con "btn-prev-page" deshabilitado
    # Pasos
    Cuando pulsa "btn-next-page"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestra solo la tarjeta de "Item 11"
    Y "pagination-info" muestra "Página 2 de 2"
    Y "btn-next-page" está deshabilitado y "btn-prev-page" habilitado

  # ID: TC-RF03-04-016
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF03-04-016 @CA-14 @happy-path @ui @regresion @riesgo-medio
  Escenario: Retroceder a la primera página
    # Precondiciones
    Dado que "ana_01" tiene 11 ítems numerados
    Y "ana_01" está en "/dashboard" en la página 2
    # Pasos
    Cuando pulsa "btn-prev-page"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestran las tarjetas de "Item 01" a "Item 10"
    Y "pagination-info" muestra "Página 1 de 2"
    Y "btn-prev-page" está deshabilitado

  # ID: TC-RF03-04-017
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF03-04-017 @CA-15 @happy-path @ui @regresion @riesgo-medio
  Escenario: Volver a la página 1 al cambiar el tamaño de página
    # Precondiciones
    Dado que "ana_01" tiene 30 ítems numerados
    Y "ana_01" está en "/dashboard" en la página 2 con el tamaño 10
    # Pasos
    Cuando elige 25 en "page-size-select"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestran 25 tarjetas, de "Item 01" a "Item 25"
    Y "pagination-info" muestra "Página 1 de 2"
