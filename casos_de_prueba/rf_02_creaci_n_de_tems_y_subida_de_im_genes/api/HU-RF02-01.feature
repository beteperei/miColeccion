# language: es
# En las tablas, las comillas dobles delimitan el valor y no se escriben: conservan los espacios; "" es un valor vacío.
# "Datos válidos": name "Goku SSJ", category "Figuras", cost_price "45.50".
@RF02 @HU-RF02-01
Característica: Registrar un ítem por API

  Antecedentes:
    Dado que existe el usuario "ana_01" y tiene un token válido
    Y no tiene ítems

  # ID: TC-API-RF02-01-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF02-01-001 @CA-01 @happy-path @api @smoke @riesgo-alto
  Escenario: Registrar un ítem con todos sus datos
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items en multipart/form-data con:
      # Datos de entrada
      | name | Goku SSJ |
      | category | Figuras |
      | description | Edición limitada |
      | cost_price | 45.50 |
      | quantity | 3 |
      | is_public | true |
    # Resultado esperado
    Entonces la respuesta es 201
    Y el cuerpo tiene solo "id", "name", "category", "description", "cost_price", "quantity", "is_public", "image_url" y "created_at", con "cost_price" y "quantity" numéricos
    Y la base de datos tiene el ítem con esos valores y el user_id de "ana_01"

  # ID: TC-API-RF02-01-002
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF02-01-002 @CA-02 @happy-path @api @regresion @riesgo-medio
  Escenario: Aplicar los valores por defecto de los campos opcionales
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y sin description, quantity, is_public ni image
      # Datos de entrada: name, category y cost_price válidos
    # Resultado esperado
    Entonces la respuesta es 201
    Y "description" es null, "is_public" false, "quantity" 1 e "image_url" "/static/placeholder.png", en la respuesta y en la base

  # ID: TC-API-RF02-01-003
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF02-01-003 @CA-03 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: Validar la longitud de name: <longitud>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y name de <longitud> letras "a"
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es <codigo>
    Y con 201 se guarda el name íntegro; con 422 no se crea ningún ítem

    # Datos de entrada
    Ejemplos:
      | longitud | codigo |
      | 1 | 422 |
      | 2 | 201 |
      | 100 | 201 |
      | 101 | 422 |

  # ID: TC-API-RF02-01-004
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF02-01-004 @CA-11 @negativo @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar un name inválido tras recortarlo
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y name <name>
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" es una lista que indica el campo "name"
    Y no se crea ningún ítem

    # Datos de entrada
    Ejemplos:
      | name |
      | "" |
      | "   " |
      | " a " |

  # ID: TC-API-RF02-01-005
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF02-01-005 @CA-10 @happy-path @api @regresion @riesgo-medio
  Escenario: Recortar los espacios de los extremos de name
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y name "  Goku SSJ  "
      # Datos de entrada: name "  Goku SSJ  "
    # Resultado esperado
    Entonces la respuesta es 201
    Y "name" en la respuesta y en la base es "Goku SSJ"

  # ID: TC-API-RF02-01-006
  # Tipo: Límite
  # Técnica: Predicción de errores
  @TC-API-RF02-01-006 @CA-03 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: Aceptar cualquier carácter en name
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y name <name>
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 201
    Y "name" en la respuesta y en la base es idéntico al enviado

    # Datos de entrada
    Ejemplos:
      | name |
      | Ñandú Ü 漫画 |
      | 100 veces el emoji "🐉" |
      | <script>alert(1)</script> |
      | '; DROP TABLE items;-- |

  # ID: TC-API-RF02-01-007
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF02-01-007 @CA-04 @negativo @api @smoke @riesgo-alto
  Esquema del escenario: Rechazar la falta del campo obligatorio <campo>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items sin el campo "<campo>"
      # Datos de entrada: el resto de datos válidos
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" es una lista que indica el campo "<campo>"
    Y no se crea ningún ítem

    # Datos de entrada
    Ejemplos:
      | campo |
      | name |
      | category |
      | cost_price |

  # ID: TC-API-RF02-01-008
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF02-01-008 @CA-05 @edge-case @api @regresion @riesgo-alto
  Esquema del escenario: Aceptar cost_price <precio>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y cost_price "<precio>"
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 201
    Y "cost_price" en la respuesta y en la base de datos es <guardado>

    # Datos de entrada
    Ejemplos:
      | precio | guardado |
      | 0 | 0.00 |
      | 0.00 | 0.00 |
      | 0.01 | 0.01 |
      | 45.5 | 45.50 |
      | 99999999.99 | 99999999.99 |

  # ID: TC-API-RF02-01-009
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF02-01-009 @CA-05 @negativo @api @regresion @riesgo-alto
  Esquema del escenario: Rechazar cost_price <precio>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y cost_price "<precio>"
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" es una lista que indica el campo "cost_price"
    Y no se crea ningún ítem

    # Datos de entrada
    Ejemplos:
      | precio |
      | 100000000 |
      | 99999999.991 |
      | 99999999.995 |
      | -0.001 |
      | -0.01 |
      | -10 |
      | +5 |
      | 10,50 |
      | 1e3 |
      | NaN |
      | Infinity |
      | abc |
      | "" |
      | . |
      | 1.2.3 |
      | "1 000" |

  # ID: TC-API-RF02-01-010
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF02-01-010 @CA-07 @edge-case @api @regresion @riesgo-alto
  Esquema del escenario: Redondear cost_price <enviado> a 2 decimales
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y cost_price "<enviado>"
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 201
    Y "cost_price" en la respuesta y en la base de datos es <guardado>

    # Datos de entrada
    Ejemplos:
      | enviado | guardado |
      | 10.999 | 11.00 |
      | 10.994 | 10.99 |
      | 10.005 | 10.01 |
      | 0.005 | 0.01 |
      | 0.004 | 0.00 |

  # ID: TC-API-RF02-01-011
  # Tipo: Límite
  # Técnica: EP
  @TC-API-RF02-01-011 @CA-20 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: Aceptar cost_price sin parte entera o decimal, o con espacios: <precio>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y cost_price <precio>
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 201
    Y "cost_price" en la respuesta y en la base de datos es <guardado>

    # Datos de entrada
    Ejemplos:
      | precio | guardado |
      | ".5" | 0.50 |
      | "5." | 5.00 |
      | " 45.50 " | 45.50 |

  # ID: TC-API-RF02-01-012
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF02-01-012 @CA-08 @happy-path @api @regresion @riesgo-medio
  Esquema del escenario: Aceptar la categoría <categoria>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y category "<categoria>"
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 201
    Y "category" en la respuesta y en la base es "<categoria>"

    # Datos de entrada
    Ejemplos:
      | categoria |
      | Figuras |
      | Cómics |
      | Cartas |
      | Videojuegos |
      | Otros |

  # ID: TC-API-RF02-01-013
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF02-01-013 @CA-09 @negativo @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar una categoría fuera de la lista
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y category <categoria>
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" es una lista que indica el campo "category"
    Y no se crea ningún ítem

    # Datos de entrada
    Ejemplos:
      | categoria |
      | Monedas |
      | figuras |
      | Comics |
      | "" |
      | " Figuras " |

  # ID: TC-API-RF02-01-014
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF02-01-014 @CA-12 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: Validar la longitud de description: <longitud>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y description de <longitud> letras "a"
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es <codigo>
    Y con 201 se guarda íntegra; con 422 no se crea ningún ítem

    # Datos de entrada
    Ejemplos:
      | longitud | codigo |
      | 500 | 201 |
      | 501 | 422 |

  # ID: TC-API-RF02-01-015
  # Tipo: Límite
  # Técnica: EP
  @TC-API-RF02-01-015 @CA-13 @edge-case @api @regresion @riesgo-bajo
  Esquema del escenario: Normalizar la description
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y description <enviada>
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 201
    Y "description" en la respuesta y en la base es <guardada>

    # Datos de entrada
    Ejemplos:
      | enviada | guardada |
      | "" | null |
      | "   " | null |
      | "  Edición 2024  " | "Edición 2024" |

  # ID: TC-API-RF02-01-016
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF02-01-016 @CA-22 @edge-case @api @regresion @riesgo-bajo
  Esquema del escenario: Contar un salto de línea como un carácter: <salto>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y una description de 249 "a", un <salto> y 250 "a"
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 201
    Y "description" tiene 500 caracteres, con el salto guardado como "\n"

    # Datos de entrada
    Ejemplos:
      | salto |
      | CRLF |
      | LF |
      | CR |

  # ID: TC-API-RF02-01-017
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF02-01-017 @CA-14 @happy-path @api @regresion @riesgo-alto
  Esquema del escenario: Guardar la visibilidad <valor>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y is_public "<valor>"
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 201
    Y "is_public" en la respuesta y en la base es el booleano <valor>

    # Datos de entrada
    Ejemplos:
      | valor |
      | true |
      | false |

  # ID: TC-API-RF02-01-018
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF02-01-018 @CA-14 @negativo @api @regresion @riesgo-alto
  Esquema del escenario: Rechazar is_public <valor>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y is_public "<valor>"
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" es una lista que indica el campo "is_public"
    Y no se crea ningún ítem

    # Datos de entrada
    Ejemplos:
      | valor |
      | 1 |
      | 0 |
      | yes |
      | on |
      | abc |
      | TRUE |

  # ID: TC-API-RF02-01-019
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF02-01-019 @CA-17 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: Aceptar quantity <cantidad>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y quantity "<cantidad>"
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 201
    Y "quantity" en la respuesta y en la base es <cantidad>

    # Datos de entrada
    Ejemplos:
      | cantidad |
      | 1 |
      | 9999 |

  # ID: TC-API-RF02-01-020
  # Tipo: Negativo
  # Técnica: BVA
  @TC-API-RF02-01-020 @CA-17 @CA-19 @negativo @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar quantity <cantidad>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y quantity "<cantidad>"
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" es una lista que indica el campo "quantity"
    Y no se crea ningún ítem

    # Datos de entrada
    Ejemplos:
      | cantidad |
      | 0 |
      | -1 |
      | 10000 |
      | 1.5 |
      | abc |

  # ID: TC-API-RF02-01-021
  # Tipo: Límite
  # Técnica: EP
  @TC-API-RF02-01-021 @CA-18 @edge-case @api @regresion @riesgo-bajo
  Escenario: Usar 1 cuando quantity llega vacío
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y quantity ""
      # Datos de entrada: quantity ""
    # Resultado esperado
    Entonces la respuesta es 201
    Y "quantity" es 1

  # ID: TC-API-RF02-01-022
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF02-01-022 @CA-06 @negativo @api @smoke @riesgo-alto
  Esquema del escenario: Rechazar el registro sin un token válido: <autorizacion>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y <autorizacion>
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 401 y el cuerpo es {"detail": "No autenticado"}
    Y no se crea ningún ítem

    # Datos de entrada
    Ejemplos:
      | autorizacion |
      | sin cabecera Authorization |
      | el token con el esquema Basic |
      | un texto que no es un JWT |
      | un token firmado con otra clave |
      | un token sin firma con "alg" none |
      | un token con el payload alterado y la firma original |
      | un token vencido |
      | un token de un usuario inexistente |
      | el token de un usuario desactivado |
      | un token cuyo username no corresponde a su user_id |

  # ID: TC-API-RF02-01-023
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF02-01-023 @CA-16 @negativo @api @regresion @riesgo-alto
  Escenario: Responder 401 antes que 422
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items sin cabecera Authorization y con cost_price "-1"
      # Datos de entrada: cost_price "-1"
    # Resultado esperado
    Entonces la respuesta es 401 y el cuerpo es {"detail": "No autenticado"}
    Y no se crea ningún ítem

  # ID: TC-API-RF02-01-024
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF02-01-024 @CA-06 @negativo @api @regresion @riesgo-alto
  Escenario: Responder 401 antes que 400
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items sin cabecera Authorization y con el archivo "foto.gif"
      # Datos de entrada: un PNG llamado foto.gif
    # Resultado esperado
    Entonces la respuesta es 401 y el cuerpo es {"detail": "No autenticado"}
    Y no se crea ningún ítem ni se guarda ningún archivo en /uploads

  # ID: TC-API-RF02-01-025
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF02-01-025 @CA-15 @happy-path @api @regresion @riesgo-bajo
  Escenario: Permitir ítems con el mismo nombre
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía dos veces POST /api/items con name "Goku SSJ"
      # Datos de entrada: datos válidos
    # Resultado esperado
    Entonces las dos respuestas son 201 con "id" distintos
    Y "ana_01" tiene dos ítems con ese nombre

  # ID: TC-API-RF02-01-026
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF02-01-026 @CA-01 @negativo @api @regresion @riesgo-alto
  Escenario: Impedir el registro a nombre de otro usuario
    # Precondiciones
    Dado que existen los usuarios "ana_01" y "bob_01"
    # Pasos
    Cuando se envía POST /api/items con datos válidos y el campo adicional user_id con el id de "bob_01"
      # Datos de entrada: token de ana_01 y user_id de bob_01
    # Resultado esperado
    Entonces la respuesta es 201
    Y el ítem queda guardado con el user_id de "ana_01"

  # ID: TC-API-RF02-01-027
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF02-01-027 @CA-21 @happy-path @api @regresion @riesgo-medio
  Escenario: Poner en marcha RF-02 sobre una base con usuarios
    # Precondiciones
    Dado una base de datos temporal con la tabla "users" anterior a RF-02, con un usuario y sin la tabla "items"
    # Pasos
    Cuando se arranca la aplicación contra esa base y se agregan a mano las columnas "is_active" y "show_quantity"
      # Datos de entrada: comando de app/README.md
    # Resultado esperado
    Entonces existe la tabla "items"
    Y el usuario existente se conserva con "show_quantity" true e "is_active" true

  # ID: TC-API-RF02-01-028
  # Tipo: Límite
  # Técnica: Predicción de errores
  @TC-API-RF02-01-028 @CA-03 @edge-case @api @regresion @riesgo-bajo
  Escenario: Rechazar un name con el carácter nulo
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y name con un carácter nulo
      # Datos de entrada: "Go\u0000ku"
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" es una lista que indica el campo "name"
    Y no se crea ningún ítem

  # ID: TC-API-RF02-01-029
  # Tipo: Límite
  # Técnica: Predicción de errores
  @TC-API-RF02-01-029 @CA-14 @edge-case @api @regresion @riesgo-bajo
  Escenario: Tratar is_public vacío como omitido
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y is_public ""
      # Datos de entrada: is_public ""
    # Resultado esperado
    Entonces la respuesta es 201
    Y "is_public" en la respuesta y en la base es false

  # ID: TC-API-RF02-01-030
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF02-01-030 @CA-17 @negativo @api @regresion @riesgo-bajo
  Esquema del escenario: Rechazar quantity con espacios o signo: <cantidad>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y quantity <cantidad>
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" es una lista que indica el campo "quantity"
    Y no se crea ningún ítem

    # Datos de entrada
    Ejemplos:
      | cantidad |
      | " 3 " |
      | "+3" |
