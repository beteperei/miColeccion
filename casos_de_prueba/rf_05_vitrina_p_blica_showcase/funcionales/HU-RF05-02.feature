# language: es
# En las tablas, las comillas dobles delimitan el valor y no se escriben: conservan los espacios; "" es un campo vacío.
# "Ítem público 7": ítem 7 de "ana_01" con name "Goku", category "Figuras", cost_price 50.00, quantity 4 e is_public true; se crea con POST /api/items.
# Solo se cubre la parte de interfaz; el comportamiento de GET y PUT /api/me/showcase-settings (200, 401, 422, aislamiento) se verifica en las pruebas de API.
@RF05 @HU-RF05-02
Característica: Configurar si la vitrina muestra la cantidad

  Antecedentes:
    Dado que los datos se reiniciaron con POST /api/test/reset
    Y existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" tiene el ítem público 7
    Y "ana_01" inició sesión y está en "/dashboard"

  # ID: TC-RF05-02-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF05-02-001 @CA-01 @CA-10 @happy-path @ui @smoke @riesgo-medio
  Escenario: Mostrar el interruptor activado por defecto junto al botón de la vitrina
    # Precondiciones
    Dado que "ana_01" recién se registró y no cambió la configuración
    # Pasos
    Cuando observa la sección de la vitrina en "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "showcase-quantity-toggle" está activado
    Y la sección contiene "btn-view-showcase"

  # ID: TC-RF05-02-002
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF05-02-002 @CA-02 @CA-11 @happy-path @ui @smoke @riesgo-medio
  Escenario: Desactivar la cantidad desde el interruptor
    # Precondiciones
    Dado que "showcase-quantity-toggle" está activado
    # Pasos
    Cuando desactiva "showcase-quantity-toggle"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se envía PUT /api/me/showcase-settings con {"show_quantity": false}
    Y "showcase-settings-msg" muestra "Configuración guardada"
    Y "showcase-quantity-toggle" está desactivado

  # ID: TC-RF05-02-003
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF05-02-003 @CA-03 @CA-11 @happy-path @ui @regresion @riesgo-medio
  Escenario: Reactivar la cantidad y conservar el valor al recargar
    # Precondiciones
    Dado que show_quantity de "ana_01" vale false y el interruptor está desactivado
    # Pasos
    Cuando activa "showcase-quantity-toggle" y recarga "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "showcase-quantity-toggle" está activado
    Y "showcase-settings-msg" mostró "Configuración guardada" tras activarlo

  # ID: TC-RF05-02-004
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF05-02-004 @CA-12 @negativo @ui @regresion @riesgo-medio
  Esquema del escenario: Revertir el interruptor ante <fallo> al guardar
    # Precondiciones
    Dado que "showcase-quantity-toggle" está activado y la petición PUT /api/me/showcase-settings <fallo> en la red del navegador
    # Pasos
    Cuando desactiva "showcase-quantity-toggle"
    # Resultado esperado
    Entonces "showcase-settings-error-msg" muestra "No se pudo completar la solicitud. Inténtalo de nuevo"
    Y "showcase-quantity-toggle" vuelve a estar activado

    # Datos de entrada
    Ejemplos:
      | fallo                  |
      | responde 500           |
      | se aborta sin conexión |

  # ID: TC-RF05-02-005
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF05-02-005 @CA-13 @negativo @ui @regresion @riesgo-alto
  Escenario: Cerrar la sesión cuando el cambio recibe 401
    # Precondiciones
    Dado que la petición PUT /api/me/showcase-settings responde 401 en la red del navegador
    # Pasos
    Cuando desactiva "showcase-quantity-toggle"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces el token se borra del navegador
    Y se muestra la ruta "/login"

  # ID: TC-RF05-02-006
  # Tipo: Positivo
  # Técnica: Tabla de Decisión
  @TC-RF05-02-006 @CA-04 @CA-06 @happy-path @ui @smoke @riesgo-alto
  Escenario: Ocultar la cantidad de todos los ítems en la vitrina tras desactivarla
    # Precondiciones
    Dado que "ana_01" tiene 3 ítems públicos y desactivó "showcase-quantity-toggle"
    # Pasos
    Cuando un visitante sin sesión abre "/showcase/ana_01"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces ninguna tarjeta contiene "showcase-item-quantity-{id}"

  # ID: TC-RF05-02-007
  # Tipo: Positivo
  # Técnica: Tabla de Decisión
  @TC-RF05-02-007 @CA-05 @happy-path @ui @regresion @riesgo-medio
  Escenario: Mostrar la cantidad en la vitrina con el interruptor activado
    # Precondiciones
    Dado que "showcase-quantity-toggle" está activado
    # Pasos
    Cuando un visitante sin sesión abre "/showcase/ana_01"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "showcase-item-quantity-7" muestra "Cantidad: 4"
