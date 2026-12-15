# language: es
# Los criterios CA-10 a CA-13 de la historia son de interfaz y están en funcionales/HU-RF05-02.feature.
@RF05 @HU-RF05-02
Característica: Configurar si la vitrina muestra la cantidad por API

  Antecedentes:
    Dado que los datos se reiniciaron
    Y existe el usuario "ana_01" y tiene un token válido
    Y "ana_01" tiene un ítem público con quantity 4

  # ID: TC-API-RF05-02-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF05-02-001 @CA-01 @happy-path @api @smoke @riesgo-medio
  Escenario: Leer el valor por defecto
    # Precondiciones: "ana_01" recién registrada
    Cuando se envía GET /api/me/showcase-settings con su token
      # Datos de entrada: token de "ana_01"
    Entonces la respuesta es 200 con {"show_quantity": true}

  # ID: TC-API-RF05-02-002
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF05-02-002 @CA-02 @happy-path @api @smoke @riesgo-alto
  Escenario: Desactivar la cantidad
    # Precondiciones: las de los antecedentes
    Cuando se envía PUT /api/me/showcase-settings con {"show_quantity": false} y su token
      # Datos de entrada: {"show_quantity": false}
    Entonces la respuesta es 200 con {"show_quantity": false}
    Y GET /api/me/showcase-settings devuelve {"show_quantity": false}

  # ID: TC-API-RF05-02-003
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF05-02-003 @CA-03 @happy-path @api @regresion @riesgo-medio
  Escenario: Reactivar la cantidad
    # Precondiciones
    Dado que show_quantity vale false
    # Pasos
    Cuando se envía PUT /api/me/showcase-settings con {"show_quantity": true} y su token
      # Datos de entrada: {"show_quantity": true}
    Entonces la respuesta es 200 con {"show_quantity": true}
    Y GET /api/me/showcase-settings devuelve {"show_quantity": true}

  # ID: TC-API-RF05-02-004
  # Tipo: Positivo
  # Técnica: Tabla de Decisión
  @TC-API-RF05-02-004 @CA-04 @happy-path @api @smoke @riesgo-alto
  Escenario: Ocultar la cantidad en la vitrina
    # Precondiciones
    Dado que show_quantity vale false
    # Pasos
    Cuando un visitante anónimo envía GET /api/showcase/ana_01
      # Datos de entrada: username "ana_01"
    Entonces ningún ítem tiene la clave "quantity"

  # ID: TC-API-RF05-02-005
  # Tipo: Positivo
  # Técnica: Tabla de Decisión
  @TC-API-RF05-02-005 @CA-05 @happy-path @api @smoke @riesgo-medio
  Escenario: Mostrar la cantidad en la vitrina
    # Precondiciones
    Dado que show_quantity vale true
    # Pasos
    Cuando un visitante anónimo envía GET /api/showcase/ana_01
      # Datos de entrada: username "ana_01"
    Entonces el ítem tiene "quantity" 4

  # ID: TC-API-RF05-02-006
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF05-02-006 @CA-06 @happy-path @api @regresion @riesgo-medio
  Escenario: Aplicar la opción a todos los ítems
    # Precondiciones
    Dado que "ana_01" tiene 3 ítems públicos y show_quantity vale false
    # Pasos
    Cuando un visitante anónimo envía GET /api/showcase/ana_01
      # Datos de entrada: username "ana_01"
    Entonces ninguno de los 3 ítems tiene la clave "quantity"

  # ID: TC-API-RF05-02-007
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF05-02-007 @CA-07 @negativo @api @smoke @riesgo-alto
  Esquema del escenario: Rechazar <metodo> sin token
    # Precondiciones: las de los antecedentes
    Cuando se envía <metodo> /api/me/showcase-settings sin cabecera Authorization
    Entonces la respuesta es 401 con {"detail": "No autenticado"}
    Y show_quantity de "ana_01" no cambió

    # Datos de entrada
    Ejemplos:
      | metodo |
      | GET    |
      | PUT    |

  # ID: TC-API-RF05-02-008
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF05-02-008 @CA-07 @negativo @api @regresion @riesgo-alto
  Esquema del escenario: Rechazar <metodo> con un token <token>
    # Precondiciones: las de los antecedentes
    Cuando se envía <metodo> /api/me/showcase-settings con un token <token>
    Entonces la respuesta es 401 con {"detail": "No autenticado"}
    Y show_quantity de "ana_01" no cambió

    # Datos de entrada
    Ejemplos:
      | metodo | token                |
      | GET    | alterado             |
      | GET    | vencido              |
      | GET    | de usuario inactivo  |
      | PUT    | alterado             |
      | PUT    | vencido              |
      | PUT    | de usuario inactivo  |

  # ID: TC-API-RF05-02-009
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF05-02-009 @CA-08 @negativo @api @smoke @riesgo-alto
  Escenario: Cambiar solo la opción propia
    # Precondiciones
    Dado que "beto_02" tiene show_quantity true
    # Pasos
    Cuando "ana_01" envía PUT /api/me/showcase-settings con {"show_quantity": false}
      # Datos de entrada: {"show_quantity": false} con el token de "ana_01"
    Entonces GET /api/me/showcase-settings de "beto_02" devuelve {"show_quantity": true}

  # ID: TC-API-RF05-02-010
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF05-02-010 @CA-09 @negativo @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar el cuerpo <cuerpo>
    # Precondiciones: las de los antecedentes
    Cuando se envía PUT /api/me/showcase-settings con el cuerpo <cuerpo> y su token
    Entonces la respuesta es 422 con el formato por defecto de FastAPI
    Y show_quantity de "ana_01" sigue en true

    # Datos de entrada
    Ejemplos:
      | cuerpo                  |
      | {"show_quantity": "si"} |
      | {"show_quantity": 2}    |
      | {"show_quantity": null} |
      | {"show_quantity": "true"} |
      | {}                      |
