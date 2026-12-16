# language: es
# Cada ENV se prueba contra un backend temporal de Compose iniciado con ese valor.
@RF06 @HU-RF06-04
Característica: Restringir los endpoints de soporte a entornos no productivos

  # ID: TC-API-RF06-04-001
  # Tipo: Positivo
  # Técnica: Tabla de Decisión
  @TC-API-RF06-04-001 @CA-01 @happy-path @api @smoke @riesgo-alto
  Esquema del escenario: Habilitar <peticion> con ENV <env>
    # Precondiciones
    Dado que el backend se ejecuta con ENV "<env>"
    # Pasos
    Cuando se envía <peticion>
    # Resultado esperado
    Entonces la respuesta no es 404

    # Datos de entrada
    Ejemplos:
      | env         | peticion                                     |
      | development | POST /api/test/reset                         |
      | development | POST /api/test/seed?username=qa_user&items=1 |
      | test        | POST /api/test/reset                         |
      | test        | POST /api/test/seed?username=qa_user&items=1 |

  # ID: TC-API-RF06-04-002
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF06-04-002 @CA-02 @negativo @api @smoke @riesgo-alto
  Esquema del escenario: Ocultar <peticion> con ENV production
    # Precondiciones
    Dado que el backend se ejecuta con ENV "production"
    # Pasos
    Cuando se envía <peticion>
    # Resultado esperado
    Entonces la respuesta es 404

    # Datos de entrada
    Ejemplos:
      | peticion                                     |
      | POST /api/test/reset                         |
      | POST /api/test/seed?username=qa_user&items=1 |

  # ID: TC-API-RF06-04-003
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-API-RF06-04-003 @CA-03 @negativo @api @smoke @riesgo-alto
  Escenario: Conservar los datos al invocar reset en producción
    # Precondiciones
    Dado que el backend se ejecuta con ENV "production" y existe "ana_01" con 2 ítems
    # Pasos
    Cuando se envía POST /api/test/reset
    # Resultado esperado
    Entonces la respuesta es 404
    Y "ana_01" y sus 2 ítems siguen en la base de datos

  # ID: TC-API-RF06-04-004
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-API-RF06-04-004 @CA-04 @negativo @api @regresion @riesgo-alto
  Escenario: No crear datos al invocar seed en producción
    # Precondiciones
    Dado que el backend se ejecuta con ENV "production" y la base está vacía
    # Pasos
    Cuando se envía POST /api/test/seed?username=qa_user&items=5
    # Resultado esperado
    Entonces la respuesta es 404
    Y no existe el usuario "qa_user" ni ítems

  # ID: TC-API-RF06-04-005
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF06-04-005 @CA-05 @negativo @api @regresion @riesgo-medio
  Escenario: Devolver el cuerpo por defecto de FastAPI en producción
    # Precondiciones
    Dado que el backend se ejecuta con ENV "production"
    # Pasos
    Cuando se envía POST /api/test/reset
    # Resultado esperado
    Entonces el cuerpo es {"detail": "Not Found"}

  # ID: TC-API-RF06-04-006
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF06-04-006 @CA-06 @negativo @api @regresion @riesgo-alto
  Esquema del escenario: Ocultar reset con ENV "<env>"
    # Precondiciones
    Dado que el backend se ejecuta con ENV "<env>"
    # Pasos
    Cuando se envía POST /api/test/reset
    # Resultado esperado
    Entonces la respuesta es 404

    # Datos de entrada
    Ejemplos:
      | env        |
      | staging    |
      | Production |
      |            |

  # ID: TC-API-RF06-04-007
  # Tipo: Límite
  # Técnica: EP
  @TC-API-RF06-04-007 @CA-07 @edge-case @api @regresion @riesgo-medio
  Escenario: Aplicar development cuando ENV no está definida
    # Precondiciones
    Dado que el backend se ejecuta sin la variable ENV
    # Pasos
    Cuando se envía POST /api/test/reset
    # Resultado esperado
    Entonces la respuesta es 200
