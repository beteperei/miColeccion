# language: es
# En las tablas, las comillas dobles delimitan el valor y no se escriben: conservan los espacios; "" es un campo vacío.
# "Datos base": item-name-input "Goku SSJ", item-category-select "Figuras", item-price-input "45.50"; item-desc-input vacío,
# item-quantity-input "1", item-public-toggle desactivado y sin archivo. Una fila de datos reemplaza solo el campo que nombra.
# Las respuestas de POST /api/items y las solicitudes se observan en la red del navegador.
@RF02 @HU-RF02-01
Característica: Registrar un ítem en la colección

  Antecedentes:
    Dado que los datos se reiniciaron con POST /api/test/reset
    Y existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" inició sesión y está en "/dashboard"

  # ID: TC-RF02-01-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF02-01-001 @CA-01 @happy-path @ui @smoke @riesgo-alto
  Escenario: Registrar un ítem público con todos los datos
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario de ítem con los datos:
      # Datos de entrada
      | item-name-input      | Goku SSJ         |
      | item-category-select | Figuras          |
      | item-desc-input      | Edición limitada |
      | item-price-input     | 45.50            |
      | item-quantity-input  | 3                |
      | item-public-toggle   | activado         |
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y el cuerpo tiene "name" "Goku SSJ", "category" "Figuras", "description" "Edición limitada", "cost_price" 45.50, "quantity" 3 e "is_public" true
    Y el cuerpo tiene "id" numérico, "image_url" "/static/placeholder.png" y "created_at"

  # ID: TC-RF02-01-002
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF02-01-002 @CA-02 @happy-path @ui @smoke @riesgo-alto
  Escenario: Registrar un ítem solo con los campos obligatorios
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario de ítem con los datos:
      # Datos de entrada
      | item-name-input      | Goku SSJ |
      | item-category-select | Figuras  |
      | item-price-input     | 45.50    |
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y el cuerpo tiene "description" null, "quantity" 1, "is_public" false e "image_url" "/static/placeholder.png"

  # ID: TC-RF02-01-003
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF02-01-003 @CA-03 @edge-case @ui @regresion @riesgo-medio
  Esquema del escenario: Aceptar un nombre en los límites de longitud: <longitud> caracteres
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base y un nombre de <longitud> letras "a"
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "name" en la respuesta tiene <longitud> caracteres

    # Datos de entrada
    Ejemplos:
      | longitud |
      | 2        |
      | 3        |
      | 99       |
      | 100      |

  # ID: TC-RF02-01-004
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF02-01-004 @CA-03 @CA-04 @CA-11 @edge-case @ui @regresion @riesgo-medio
  Esquema del escenario: Rechazar un nombre fuera de los límites: <caso>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base y item-name-input <nombre>
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 422
    Y "item-error-msg" muestra "Revisa el campo nombre"
    Y el modal sigue abierto y conserva lo escrito
    Y no se muestra "item-success-msg"

    # Datos de entrada
    Ejemplos:
      | nombre         | caso                     |
      | ""             | vacío                    |
      | "a"            | 1 carácter               |
      | 101 letras "a" | 101 caracteres           |
      | "     "        | solo espacios            |
      | " a "          | 1 carácter tras recortar |

  # ID: TC-RF02-01-005
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF02-01-005 @CA-10 @happy-path @ui @regresion @riesgo-medio
  Escenario: Guardar el nombre sin los espacios de los extremos
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario de ítem con los datos:
      # Datos de entrada
      | item-name-input      | "  Goku SSJ  " |
      | item-category-select | Figuras        |
      | item-price-input     | 45.50          |
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "name" en la respuesta es "Goku SSJ"

  # ID: TC-RF02-01-006
  # Tipo: Positivo
  # Técnica: Predicción de errores
  @TC-RF02-01-006 @CA-01 @happy-path @ui @regresion @riesgo-alto
  Esquema del escenario: Guardar como texto literal un nombre con <caso>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base y item-name-input <nombre>
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "name" en la respuesta es <nombre>
    Y no se abre ningún diálogo del navegador

    # Datos de entrada
    Ejemplos:
      | nombre                      | caso             |
      | "Pokémon 🎴 ñandú"           | Unicode y emojis |
      | "<script>alert(1)</script>" | código HTML      |
      | "'; DROP TABLE items;--"    | sintaxis SQL     |

  # ID: TC-RF02-01-007
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF02-01-007 @CA-08 @happy-path @ui @regresion @riesgo-medio
  Esquema del escenario: Registrar un ítem de la categoría <categoria>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base e item-category-select <categoria>
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "category" en la respuesta es "<categoria>"

    # Datos de entrada
    Ejemplos:
      | categoria   |
      | Figuras     |
      | Cómics      |
      | Cartas      |
      | Videojuegos |
      | Otros       |

  # ID: TC-RF02-01-008
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF02-01-008 @CA-04 @negativo @ui @regresion @riesgo-medio
  Escenario: Rechazar un ítem sin categoría seleccionada
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario de ítem con los datos:
      # Datos de entrada
      | item-name-input  | Goku SSJ |
      | item-price-input | 45.50    |
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 422
    Y "item-error-msg" muestra "Revisa el campo categoría"
    Y el modal sigue abierto y conserva lo escrito
    Y no se muestra "item-success-msg"

  # ID: TC-RF02-01-009
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF02-01-009 @CA-05 @edge-case @ui @regresion @riesgo-alto
  Esquema del escenario: Aceptar un precio en los límites del rango: <precio>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base e item-price-input "<precio>"
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "cost_price" en la respuesta es <guardado>

    # Datos de entrada
    Ejemplos:
      | precio      | guardado    |
      | 0           | 0.00        |
      | 0.00        | 0.00        |
      | 0.01        | 0.01        |
      | 45.5        | 45.50       |
      | 99999999.98 | 99999999.98 |
      | 99999999.99 | 99999999.99 |

  # ID: TC-RF02-01-010
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF02-01-010 @CA-05 @edge-case @ui @regresion @riesgo-alto
  Esquema del escenario: Rechazar un precio fuera del rango: <precio>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base e item-price-input "<precio>"
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 422
    Y "item-error-msg" muestra "Revisa el campo precio"
    Y el modal sigue abierto y conserva lo escrito
    Y no se muestra "item-success-msg"

    # Datos de entrada
    Ejemplos:
      | precio       |
      | -0.001       |
      | -0.01        |
      | -10          |
      | 99999999.991 |
      | 100000000.00 |

  # ID: TC-RF02-01-011
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF02-01-011 @CA-04 @CA-05 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Rechazar un precio con formato inválido: <caso>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base e item-price-input <precio>
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 422
    Y "item-error-msg" muestra "Revisa el campo precio"
    Y el modal sigue abierto y conserva lo escrito
    Y no se muestra "item-success-msg"

    # Datos de entrada
    Ejemplos:
      | precio     | caso                |
      | ""         | vacío               |
      | "   "      | solo espacios       |
      | "10,50"    | coma decimal        |
      | "1e3"      | notación científica |
      | "NaN"      | no es un número     |
      | "Infinity" | infinito            |
      | "abc"      | texto               |

  # ID: TC-RF02-01-012
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF02-01-012 @CA-07 @edge-case @ui @regresion @riesgo-alto
  Esquema del escenario: Redondear a 2 decimales el precio <enviado>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base e item-price-input "<enviado>"
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "cost_price" en la respuesta es <guardado>

    # Datos de entrada
    Ejemplos:
      | enviado | guardado |
      | 10.994  | 10.99    |
      | 10.995  | 11.00    |
      | 10.999  | 11.00    |
      | 10.005  | 10.01    |
      | 0.004   | 0.00     |
      | 0.005   | 0.01     |

  # ID: TC-RF02-01-013
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF02-01-013 @CA-17 @edge-case @ui @regresion @riesgo-alto
  Esquema del escenario: Aceptar una cantidad en los límites del rango: <cantidad>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base e item-quantity-input "<cantidad>"
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "quantity" en la respuesta es <cantidad>

    # Datos de entrada
    Ejemplos:
      | cantidad |
      | 1        |
      | 2        |
      | 9998     |
      | 9999     |

  # ID: TC-RF02-01-014
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF02-01-014 @CA-17 @edge-case @ui @regresion @riesgo-alto
  Esquema del escenario: Rechazar una cantidad inválida: <caso>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base e item-quantity-input "<cantidad>"
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 422
    Y "item-error-msg" muestra "Revisa el campo cantidad"
    Y el modal sigue abierto y conserva lo escrito
    Y no se muestra "item-success-msg"

    # Datos de entrada
    Ejemplos:
      | cantidad | caso            |
      | -1       | negativa        |
      | 10000    | sobre el máximo |
      | 1.5      | decimal         |
      | abc      | texto           |

  # ID: TC-RF02-01-015
  # Tipo: Límite
  # Técnica: EP
  @TC-RF02-01-015 @CA-18 @edge-case @ui @regresion @riesgo-alto
  Escenario: Guardar cantidad 1 cuando el campo queda vacío
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base e item-quantity-input ""
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "quantity" en la respuesta es 1

  # ID: TC-RF02-01-016
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF02-01-016 @CA-12 @edge-case @ui @regresion @riesgo-medio
  Esquema del escenario: Aceptar una descripción de <longitud> caracteres
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base y una descripción de <longitud> letras "a"
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "description" en la respuesta tiene <longitud> caracteres

    # Datos de entrada
    Ejemplos:
      | longitud |
      | 499      |
      | 500      |

  # ID: TC-RF02-01-017
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF02-01-017 @CA-12 @edge-case @ui @regresion @riesgo-medio
  Escenario: Rechazar una descripción de 501 caracteres
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base y una descripción de 501 letras "a"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 422
    Y "item-error-msg" muestra "Revisa el campo descripción"
    Y el modal sigue abierto y conserva lo escrito
    Y no se muestra "item-success-msg"

  # ID: TC-RF02-01-018
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF02-01-018 @CA-13 @happy-path @ui @regresion @riesgo-bajo
  Esquema del escenario: Normalizar la descripción: <caso>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base e item-desc-input <enviada>
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "description" en la respuesta es <guardada>

    # Datos de entrada
    Ejemplos:
      | enviada            | guardada       | caso                     |
      | ""                 | null           | vacía                    |
      | "   "              | null           | solo espacios            |
      | "  Edición 2024  " | "Edición 2024" | espacios en los extremos |

  # ID: TC-RF02-01-019
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF02-01-019 @CA-15 @happy-path @ui @regresion @riesgo-medio
  Escenario: Registrar un segundo ítem con el mismo nombre
    # Precondiciones
    Dado que "ana_01" ya registró un ítem "Goku SSJ"
    Y el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y el "id" de la respuesta es distinto del "id" del primer ítem

  # ID: TC-RF02-01-020
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF02-01-020 @CA-19 @edge-case @ui @regresion @riesgo-alto
  Escenario: Rechazar la cantidad 0 al crear
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base e item-quantity-input "0"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 422
    Y "item-error-msg" muestra "Revisa el campo cantidad"
    Y el modal sigue abierto y conserva lo escrito
    Y no se muestra "item-success-msg"

  # ID: TC-RF02-01-021
  # Tipo: Positivo
  # Técnica: Predicción de errores
  @TC-RF02-01-021 @CA-20 @happy-path @ui @regresion @riesgo-medio
  Esquema del escenario: Aceptar el precio <precio> y guardarlo con 2 decimales
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base e item-price-input <precio>
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "cost_price" en la respuesta es <guardado>

    # Datos de entrada
    Ejemplos:
      | precio    | guardado |
      | ".5"      | 0.50     |
      | "5."      | 5.00     |
      | " 45.50 " | 45.50    |

  # ID: TC-RF02-01-022
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF02-01-022 @CA-22 @edge-case @ui @regresion @riesgo-medio
  Escenario: Contar cada salto de línea de la descripción como un solo carácter
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base y en item-desc-input 249 letras "a", un salto de línea y 250 letras "a"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "description" en la respuesta tiene 500 caracteres, con el salto de línea como "\n"
