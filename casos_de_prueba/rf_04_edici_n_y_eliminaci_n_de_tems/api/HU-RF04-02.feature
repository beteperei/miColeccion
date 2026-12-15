# language: es
@RF04 @HU-RF04-02
Característica: Eliminar un ítem propio por API

  Antecedentes:
    Dado que los datos se reiniciaron
    Y existe el usuario "ana_01" y tiene un token válido
    Y "ana_01" tiene un ítem "Goku" (50.00, cantidad 2) con imagen propia

  # ID: TC-API-RF04-02-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF04-02-001 @CA-01 @happy-path @api @smoke @riesgo-alto
  Escenario: Eliminar un ítem propio
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía DELETE /api/items/{id}
      # Datos de entrada: id del ítem
    # Resultado esperado
    Entonces la respuesta es 204 sin cuerpo
    Y GET /api/items ya no incluye el ítem

  # ID: TC-API-RF04-02-002
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF04-02-002 @CA-02 @happy-path @api @smoke @riesgo-alto
  Escenario: Recalcular las métricas tras eliminar
    # Precondiciones
    # Precondiciones: las de los antecedentes
    Y "ana_01" tiene otro ítem de 10.00 con cantidad 1
    # Pasos
    Cuando se envía DELETE /api/items/{id}
      # Datos de entrada: id del ítem
    # Resultado esperado
    Entonces GET /api/items devuelve total_items 1 y total_investment 10.00

  # ID: TC-API-RF04-02-003
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-API-RF04-02-003 @CA-03 @negativo @api @regresion @riesgo-medio
  Escenario: Rechazar eliminar un ítem ya eliminado
    # Precondiciones
    # Precondiciones: las de los antecedentes
    Y el ítem ya fue eliminado
    # Pasos
    Cuando se envía DELETE /api/items/{id}
      # Datos de entrada: id eliminado
    # Resultado esperado
    Entonces la respuesta es 404 con {"detail": "Ítem no encontrado"}

  # ID: TC-API-RF04-02-004
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF04-02-004 @CA-04 @negativo @api @smoke @riesgo-alto
  Escenario: Rechazar eliminar un ítem de otro usuario
    # Precondiciones
    # Precondiciones: las de los antecedentes
    Y "beto_02" tiene un ítem
    # Pasos
    Cuando "ana_01" envía DELETE /api/items/{id de beto}
      # Datos de entrada: id ajeno
    # Resultado esperado
    Entonces la respuesta es 403 con {"detail": "No tienes permiso sobre este ítem"}
    Y el ítem de beto_02 sigue existiendo

  # ID: TC-API-RF04-02-005
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF04-02-005 @CA-05 @negativo @api @regresion @riesgo-medio
  Escenario: Responder 404 si el ítem no existe
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía DELETE /api/items/99999
      # Datos de entrada: id 99999
    # Resultado esperado
    Entonces la respuesta es 404 con {"detail": "Ítem no encontrado"}

  # ID: TC-API-RF04-02-006
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF04-02-006 @CA-06 @negativo @api @smoke @riesgo-alto
  Esquema del escenario: Rechazar eliminar con la autorización <caso>
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía DELETE /api/items/{id} con la autorización <caso>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces la respuesta es 401 con {"detail": "No autenticado"}
    Y el ítem sigue existiendo

    # Datos de entrada
    Ejemplos:
      | caso |
      | sin cabecera |
      | token con firma inválida |
      | token vencido |
      | usuario inactivo |

  # ID: TC-API-RF04-02-007
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF04-02-007 @CA-07 @happy-path @api @regresion @riesgo-medio
  Escenario: Borrar de /uploads el archivo del ítem eliminado
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía DELETE /api/items/{id}
      # Datos de entrada: id del ítem
    # Resultado esperado
    Entonces el archivo de su imagen ya no existe en /uploads

  # ID: TC-API-RF04-02-008
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF04-02-008 @CA-08 @negativo @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar el identificador <id>
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía DELETE /api/items/<id>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces la respuesta es 422

    # Datos de entrada
    Ejemplos:
      | id |
      | abc |
      | 0 |
      | -1 |
      | 1.5 |

  # ID: TC-API-RF04-02-009
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF04-02-009 @CA-09 @negativo @api @regresion @riesgo-alto
  Escenario: Aplicar la precedencia 401, 404, 422
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envían DELETE /api/items/99999 sin token, DELETE /api/items/99999 con token y DELETE /api/items/abc con token
      # Datos de entrada: ids 99999 y abc
    # Resultado esperado
    Entonces la primera responde 401, la segunda 404 y la tercera 422

  # ID: TC-API-RF04-02-010
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF04-02-010 @CA-07 @happy-path @api @regresion @riesgo-medio
  Escenario: No borrar el placeholder al eliminar un ítem sin imagen
    # Precondiciones
    Dado que el ítem se creó sin imagen y usa /static/placeholder.png
    # Pasos
    Cuando se envía DELETE /api/items/{id}
      # Datos de entrada: id del ítem
    # Resultado esperado
    Entonces la respuesta es 204 y placeholder.png sigue existiendo en /uploads

