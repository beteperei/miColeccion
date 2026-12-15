# language: es
# Los ítems se crean con POST /api/items. El estado "se conserva" se verifica contra la base de datos y /uploads.
@RF04 @HU-RF04-01
Característica: Actualizar un ítem propio por API

  Antecedentes:
    Dado que los datos se reiniciaron
    Y existe el usuario "ana_01" y tiene un token válido
    Y "ana_01" tiene un ítem "Goku" (Figuras, 50.00, cantidad 2, is_public false) con imagen propia

  # ID: TC-API-RF04-01-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF04-01-001 @CA-01 @happy-path @api @smoke @riesgo-alto
  Escenario: Actualizar todos los campos del ítem
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía PUT /api/items/{id} con name, category, description, cost_price, quantity e is_public
      # Datos de entrada: name Goku SSJ, category Cómics, description Edición 2, cost_price 60.50, quantity 3, is_public true
    # Resultado esperado
    Entonces la respuesta es 200 con los valores nuevos, cost_price y quantity numéricos
    Y id y created_at no cambian y GET /api/items devuelve el ítem con los valores nuevos

  # ID: TC-API-RF04-01-002
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF04-01-002 @CA-02 @happy-path @api @regresion @riesgo-alto
  Escenario: Conservar la imagen si no se envía una nueva
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía PUT /api/items/{id} solo con name sin el campo image
      # Datos de entrada: name Goku SSJ
    # Resultado esperado
    Entonces la respuesta es 200 y image_url no cambia

  # ID: TC-API-RF04-01-003
  # Tipo: Positivo
  # Técnica: BVA
  @TC-API-RF04-01-003 @CA-03 @happy-path @api @smoke @riesgo-alto
  Escenario: Reemplazar la imagen por un PNG de 5 242 880 bytes
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía PUT /api/items/{id} con image PNG de 5 242 880 bytes
      # Datos de entrada: image PNG de 5 MB exactos
    # Resultado esperado
    Entonces la respuesta es 200 e image_url es nueva y distinta de la anterior
    Y el archivo nuevo existe en /uploads y se entrega byte a byte

  # ID: TC-API-RF04-01-004
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF04-01-004 @CA-04 @happy-path @api @regresion @riesgo-medio
  Escenario: Borrar de /uploads la imagen anterior al reemplazarla
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía PUT /api/items/{id} con image PNG válido
      # Datos de entrada: image PNG válido
    # Resultado esperado
    Entonces el archivo de la imagen anterior ya no existe en /uploads

  # ID: TC-API-RF04-01-005
  # Tipo: Negativo
  # Técnica: EP / BVA
  @TC-API-RF04-01-005 @CA-05 @negativo @api @regresion @riesgo-alto
  Esquema del escenario: Rechazar la imagen nueva <imagen>
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía PUT /api/items/{id} con image <imagen>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces la respuesta es 400 con el detail <detalle>
    Y el ítem conserva sus valores e imagen y no se guarda ningún archivo nuevo

    # Datos de entrada
    Ejemplos:
      | imagen | detalle |
      | GIF | Formato de imagen no soportado |
      | texto con extensión .png | Formato de imagen no soportado |
      | PNG con extensión .jpg | Formato de imagen no soportado |
      | PNG de 26 000 000 de píxeles | Formato de imagen no soportado |
      | PNG de 5 242 881 bytes | La imagen supera el máximo de 5 MB |

  # ID: TC-API-RF04-01-006
  # Tipo: Negativo
  # Técnica: EP / BVA
  @TC-API-RF04-01-006 @CA-06 @negativo @api @regresion @riesgo-alto
  Esquema del escenario: Rechazar el campo inválido <campo> = <valor>
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía PUT /api/items/{id} con <campo> igual a <valor>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces la respuesta es 422 con el formato de FastAPI que indica <campo>
    Y el ítem conserva todos sus valores

    # Datos de entrada
    Ejemplos:
      | campo | valor |
      | name | a |
      | name | (solo espacios) |
      | name | 101 caracteres |
      | category | Peluches |
      | description | 501 caracteres |
      | cost_price | -1 |
      | cost_price | 5,50 |
      | cost_price | 99999999.991 |
      | quantity | 10000 |
      | quantity | -1 |
      | quantity | 1.5 |
      | quantity | abc |
      | is_public | yes |

  # ID: TC-API-RF04-01-007
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF04-01-007 @CA-07 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: Aceptar y normalizar el valor límite <campo> = <enviado>
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía PUT /api/items/{id} con <campo> igual a <enviado>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces la respuesta es 200 y el ítem guarda <guardado>

    # Datos de entrada
    Ejemplos:
      | campo | enviado | guardado |
      | name | (  ab  ) | ab |
      | quantity | 1 | 1 |
      | quantity | 9999 | 9999 |
      | cost_price | 0 | 0.00 |
      | cost_price | 99999999.99 | 99999999.99 |
      | cost_price | 10.005 | 10.01 |
      | cost_price | .5 | 0.50 |
      | description | (vacío) | null |

  # ID: TC-API-RF04-01-008
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF04-01-008 @CA-08 @negativo @api @smoke @riesgo-alto
  Escenario: Rechazar la edición de un ítem de otro usuario
    # Precondiciones
    # Precondiciones: las de los antecedentes
    Y "beto_02" tiene un ítem "Item de Beto"
    # Pasos
    Cuando "ana_01" envía PUT /api/items/{id de beto} con name "Robado"
      # Datos de entrada: name Robado
    # Resultado esperado
    Entonces la respuesta es 403 con {"detail": "No tienes permiso sobre este ítem"}
    Y el ítem de beto_02 conserva todos sus valores

  # ID: TC-API-RF04-01-009
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF04-01-009 @CA-09 @negativo @api @regresion @riesgo-medio
  Escenario: Responder 404 si el ítem no existe
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía PUT /api/items/99999 con name Nada
      # Datos de entrada: name Nada
    # Resultado esperado
    Entonces la respuesta es 404 con {"detail": "Ítem no encontrado"}

  # ID: TC-API-RF04-01-010
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF04-01-010 @CA-10 @negativo @api @smoke @riesgo-alto
  Esquema del escenario: Rechazar la edición con la autorización <caso>
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía PUT /api/items/{id} con la autorización <caso>
      # Datos de entrada: tabla Ejemplos
    # Resultado esperado
    Entonces la respuesta es 401 con {"detail": "No autenticado"}
    Y el ítem conserva todos sus valores

    # Datos de entrada
    Ejemplos:
      | caso |
      | sin cabecera |
      | token con firma inválida |
      | token vencido |
      | usuario inactivo |

  # ID: TC-API-RF04-01-011
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF04-01-011 @CA-11 @happy-path @api @regresion @riesgo-alto
  Esquema del escenario: Conservar los campos no enviados con is_public <valor>
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía PUT /api/items/{id} solo con name Goku SSJ
      # Datos de entrada: is_public previo <valor>
    # Resultado esperado
    Entonces la respuesta es 200 y los demás campos, incluido is_public, conservan su valor

    # Datos de entrada
    Ejemplos:
      | valor |
      | false |
      | true |

  # ID: TC-API-RF04-01-012
  # Tipo: Negativo
  # Técnica: BVA
  @TC-API-RF04-01-012 @CA-12 @negativo @api @regresion @riesgo-alto
  Escenario: Rechazar quantity 0
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía PUT /api/items/{id} con quantity 0
      # Datos de entrada: quantity 0
    # Resultado esperado
    Entonces la respuesta es 422
    Y el ítem conserva todos sus valores

  # ID: TC-API-RF04-01-013
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF04-01-013 @CA-13 @negativo @api @regresion @riesgo-alto
  Escenario: Aplicar la precedencia 401, 404, 403, 422
    # Precondiciones
    # Precondiciones: las de los antecedentes
    Y "beto_02" tiene un ítem
    # Pasos
    Cuando se envían cuatro PUT combinando token, existencia, propiedad y datos inválidos
      # Datos de entrada: name a; image foto.gif
    # Resultado esperado
    Entonces ajeno con name a da 403; inexistente con token da 404; inexistente sin token da 401
    Y propio con name a e image gif da 422

  # ID: TC-API-RF04-01-014
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF04-01-014 @CA-14 @negativo @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar el identificador <id>
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía PUT /api/items/<id>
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

  # ID: TC-API-RF04-01-015
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF04-01-015 @CA-15 @happy-path @api @smoke @riesgo-alto
  Escenario: Recalcular las métricas tras editar precio y cantidad
    # Precondiciones
    # Precondiciones: las de los antecedentes
    Y "ana_01" tiene otro ítem de 50.00 con cantidad 1
    # Pasos
    Cuando se envía PUT /api/items/{id} con cost_price 60 y quantity 3
      # Datos de entrada: cost_price 60, quantity 3
    # Resultado esperado
    Entonces GET /api/items devuelve total_items 4 y total_investment 230.00

  # ID: TC-API-RF04-01-016
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF04-01-016 @CA-16 @happy-path @api @regresion @riesgo-bajo
  Escenario: Permitir un nombre duplicado
    # Precondiciones
    # Precondiciones: las de los antecedentes
    Y "ana_01" tiene otro ítem "Vegeta"
    # Pasos
    Cuando se envía PUT /api/items/{id} con name Vegeta
      # Datos de entrada: name Vegeta
    # Resultado esperado
    Entonces la respuesta es 200

  # ID: TC-API-RF04-01-017
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF04-01-017 @CA-17 @edge-case @api @regresion @riesgo-medio
  Escenario: Tratar un archivo de 0 bytes como no enviado
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía PUT /api/items/{id} con image foto.gif de 0 bytes
      # Datos de entrada: image de 0 bytes
    # Resultado esperado
    Entonces la respuesta es 200 e image_url no cambia

  # ID: TC-API-RF04-01-018
  # Tipo: Límite
  # Técnica: Predicción de errores
  @TC-API-RF04-01-018 @CA-18 @edge-case @api @regresion @riesgo-medio
  Escenario: Aceptar una solicitud sin ningún campo
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía PUT /api/items/{id} con un multipart vacío
      # Datos de entrada: ninguno
    # Resultado esperado
    Entonces la respuesta es 200 y el ítem conserva todos sus valores

  # ID: TC-API-RF04-01-019
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF04-01-019 @CA-19 @negativo @api @regresion @riesgo-medio
  Escenario: Rechazar quantity enviada vacía
    # Precondiciones
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía PUT /api/items/{id} con quantity vacío
      # Datos de entrada: quantity vacío
    # Resultado esperado
    Entonces la respuesta es 422
    Y el ítem conserva todos sus valores

  # ID: TC-API-RF04-01-020
  # Tipo: Límite
  # Técnica: Predicción de errores
  @TC-API-RF04-01-020 @CA-20 @edge-case @api @regresion @riesgo-medio
  Escenario: Poner description en null al enviarla vacía
    # Precondiciones
    # Precondiciones: las de los antecedentes
    Y el ítem tiene description "Edición 2"
    # Pasos
    Cuando se envía PUT /api/items/{id} con description vacía
      # Datos de entrada: description vacía
    # Resultado esperado
    Entonces la respuesta es 200 y description es null

  # ID: TC-API-RF04-01-021
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF04-01-021 @CA-04 @happy-path @api @regresion @riesgo-medio
  Escenario: No borrar el placeholder al reemplazar la imagen
    # Precondiciones
    Dado que el ítem se creó sin imagen y usa /static/placeholder.png
    # Pasos
    Cuando se envía PUT /api/items/{id} con image PNG válido
      # Datos de entrada: image PNG válido
    # Resultado esperado
    Entonces la respuesta es 200 e image_url es nueva
    Y placeholder.png sigue existiendo en /uploads

