# language: es
# CA-04 requiere detener la base de datos de Compose; los entornos de CA-02 se levantan en contenedores temporales.
@RF06 @HU-RF06-03
Característica: Verificar la salud del servicio por API

  # ID: TC-API-RF06-03-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF06-03-001 @CA-01 @happy-path @api @smoke @riesgo-alto
  Escenario: Consultar la salud con el servicio sano
    # Precondiciones
    Dado que el backend y la base de datos están en ejecución
    # Pasos
    Cuando se envía GET /api/health
    # Resultado esperado
    Entonces la respuesta es 200 con {"status": "ok", "database": "connected"}

  # ID: TC-API-RF06-03-002
  # Tipo: Positivo
  # Técnica: Partición de equivalencia por entorno
  @TC-API-RF06-03-002 @CA-02 @happy-path @api @regresion @riesgo-alto
  Esquema del escenario: Consultar la salud con ENV <env>
    # Precondiciones
    Dado que el backend se ejecuta con ENV "<env>"
    # Pasos
    Cuando se envía GET /api/health
    # Resultado esperado
    Entonces la respuesta es 200 con {"status": "ok", "database": "connected"}

    # Datos de entrada
    Ejemplos:
      | env         |
      | development |
      | test        |
      | production  |

  # ID: TC-API-RF06-03-003
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF06-03-003 @CA-03 @happy-path @api @smoke @riesgo-medio
  Escenario: Consultar la salud sin autenticación
    # Precondiciones
    Dado que la petición no lleva cabecera Authorization
    # Pasos
    Cuando se envía GET /api/health
    # Resultado esperado
    Entonces la respuesta es 200

  # ID: TC-API-RF06-03-004
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF06-03-004 @CA-04 @negativo @api @regresion @riesgo-alto
  Escenario: Consultar la salud con la base de datos detenida
    # Precondiciones
    Dado que la base de datos está detenida
    # Pasos
    Cuando se envía GET /api/health
    # Resultado esperado
    Entonces la respuesta es 503 con {"status": "error", "database": "disconnected"}
