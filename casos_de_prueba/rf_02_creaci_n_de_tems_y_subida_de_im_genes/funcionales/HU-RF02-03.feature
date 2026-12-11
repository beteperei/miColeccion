# language: es
# En las tablas, las comillas dobles delimitan el valor y no se escriben: conservan los espacios; "" es un campo vacío.
# "Datos base": item-name-input "Goku SSJ", item-category-select "Figuras", item-price-input "45.50"; item-desc-input vacío,
# item-quantity-input "1", item-public-toggle desactivado y sin archivo. Una fila de datos reemplaza solo el campo que nombra.
# Las respuestas de POST /api/items y las solicitudes se observan en la red del navegador.
@RF02 @HU-RF02-03
Característica: Registrar un ítem desde el dashboard

  Antecedentes:
    Dado que los datos se reiniciaron con POST /api/test/reset
    Y existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" inició sesión y está en "/dashboard"

  # ID: TC-RF02-03-001
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF02-03-001 @CA-01 @happy-path @ui @smoke @riesgo-medio
  Escenario: Mostrar el formulario con sus valores iniciales
    # Precondiciones
    Dado que el formulario de ítem está cerrado
    # Pasos
    Cuando pulsa "btn-open-create-modal"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestra un modal con "item-name-input", "item-category-select", "item-desc-input", "item-price-input", "item-quantity-input", "item-public-toggle", "item-image-input", "item-save-btn" y "item-cancel-btn"
    Y "item-category-select" muestra "Selecciona una categoría"
    Y "item-quantity-input" tiene el valor "1" y "item-public-toggle" está desactivado
    Y "item-name-input", "item-desc-input", "item-price-input" e "item-image-input" están vacíos

  # ID: TC-RF02-03-002
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF02-03-002 @CA-02 @happy-path @ui @smoke @riesgo-alto
  Escenario: Cerrar el modal y confirmar el registro al guardar
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    Y completó los datos base
    # Pasos
    Cuando pulsa "item-save-btn"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se envía una solicitud POST /api/items con la cabecera "Authorization: Bearer" y el token de la sesión
    Y la respuesta tiene el código 201
    Y el modal se cierra
    Y "item-success-msg" muestra "Ítem guardado"

  # ID: TC-RF02-03-003
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF02-03-003 @CA-03 @happy-path @ui @regresion @riesgo-alto
  Escenario: Registrar un ítem público con una fotografía de 5 MB
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    Y completó los datos base, activó "item-public-toggle" y eligió un PNG de 5242880 bytes
    # Pasos
    Cuando pulsa "item-save-btn"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y el cuerpo tiene "is_public" true y una "image_url" distinta de "/static/placeholder.png"

  # ID: TC-RF02-03-004
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF02-03-004 @CA-04 @negativo @ui @regresion @riesgo-medio
  Escenario: Validar solo en el backend y conservar lo escrito
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    Y completó los datos base con item-price-input "-1" y descripción "Edición limitada"
    # Pasos
    Cuando pulsa "item-save-btn"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se envía la solicitud POST /api/items sin validación previa del navegador
    Y la respuesta de POST /api/items tiene el código 422
    Y "item-error-msg" muestra "Revisa el campo precio"
    Y el modal sigue abierto y conserva lo escrito
    Y no se muestra "item-success-msg"

  # ID: TC-RF02-03-005
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF02-03-005 @CA-05 @negativo @ui @regresion @riesgo-alto
  Escenario: Enviar una sola solicitud al pulsar dos veces guardar
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    Y completó los datos base
    Y la respuesta de POST /api/items demora 3 segundos
    # Pasos
    Cuando pulsa dos veces seguidas "item-save-btn"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "item-save-btn" queda deshabilitado hasta recibir la respuesta
    Y se envía una sola solicitud POST /api/items
    Y no se muestra "item-error-msg"

  # ID: TC-RF02-03-006
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-RF02-03-006 @CA-06 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Cerrar la sesión cuando la API rechaza el token: <caso>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    Y completó los datos base con item-price-input "<precio>"
    Y <estado>
    # Pasos
    Cuando pulsa "item-save-btn"
    # Resultado esperado
    Entonces se muestra la ruta "/login"
    Y localStorage no tiene la clave "access_token"
    Y no se muestra "item-success-msg"

    # Datos de entrada
    Ejemplos:
      | estado                                                                              | precio | caso                      |
      | el token de localStorage se reemplazó por uno con "exp" en el pasado                | 45.50  | vencido                   |
      | el token de localStorage se reemplazó por uno firmado con otra clave                | 45.50  | firma inválida            |
      | el token de localStorage se reemplazó por el texto "no-es-un-jwt"                   | 45.50  | ilegible                  |
      | se borró la clave "access_token" de localStorage                                    | 45.50  | ausente                   |
      | el usuario se eliminó con POST /api/test/reset                                      | 45.50  | usuario inexistente       |
      | el token de localStorage se reemplazó por uno con "exp" en el pasado                | -1     | vencido y precio inválido |
      | el usuario se desactivó en la base de datos (is_active = false)                     | 45.50  | usuario inactivo          |
      | se hizo POST /api/test/reset y se registró "otro_01", que recibe el mismo "user_id" | 45.50  | username distinto         |

  # ID: TC-RF02-03-007
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF02-03-007 @CA-07 @happy-path @ui @regresion @riesgo-medio
  Escenario: Cancelar el registro sin enviar datos
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    Y completó los datos base
    # Pasos
    Cuando pulsa "item-cancel-btn"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces el modal se cierra
    Y no se envía ninguna solicitud POST /api/items
    Y no se muestra "item-success-msg"

  # ID: TC-RF02-03-008
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF02-03-008 @CA-08 @happy-path @ui @regresion @riesgo-medio
  Esquema del escenario: Mostrar el formulario vacío al reabrirlo después de <accion>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    Y completó todos los campos, activó "item-public-toggle", eligió "foto.png" y cerró el modal al <accion>
    # Pasos
    Cuando pulsa "btn-open-create-modal"
    # Resultado esperado
    Entonces "item-name-input", "item-desc-input", "item-price-input" e "item-image-input" están vacíos
    Y "item-category-select" muestra "Selecciona una categoría"
    Y "item-quantity-input" tiene el valor "1" y "item-public-toggle" está desactivado

    # Datos de entrada
    Ejemplos:
      | accion   |
      | cancelar |
      | guardar  |

  # ID: TC-RF02-03-009
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF02-03-009 @CA-09 @happy-path @ui @regresion @riesgo-medio
  Escenario: Corregir la imagen rechazada y guardar sin volver a escribir
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    Y completó los datos base y eligió un GIF, que se descartó con "Formato de imagen no soportado"
    Y los demás campos conservan lo escrito
    # Pasos
    Cuando elige "foto.png" en item-image-input y pulsa "item-save-btn"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y el modal se cierra

  # ID: TC-RF02-03-010
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-RF02-03-010 @CA-10 @negativo @ui @regresion @riesgo-medio
  Esquema del escenario: Informar solo el primer campo inválido según el orden del formulario: <caso>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base y <datos>
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 422
    Y "item-error-msg" muestra "<mensaje>"
    Y el modal sigue abierto y conserva lo escrito
    Y no se muestra "item-success-msg"

    # Datos de entrada
    Ejemplos:
      | datos                                       | mensaje                     | caso                 |
      | todos los campos obligatorios sin completar | Revisa el campo nombre      | formulario vacío     |
      | sin categoría y precio "-1"                 | Revisa el campo categoría   | categoría y precio   |
      | descripción de 501 caracteres y precio "-1" | Revisa el campo descripción | descripción y precio |
      | precio "-1" y cantidad "-1"                 | Revisa el campo precio      | precio y cantidad    |
      | cantidad "-1" y un "foto.png" cuyo contenido es texto                      | Revisa el campo cantidad    | cantidad e imagen    |

  # ID: TC-RF02-03-011
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF02-03-011 @CA-11 @negativo @ui @regresion @riesgo-medio
  Esquema del escenario: Informar un fallo del servidor o de conexión: <caso>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    Y completó los datos base
    Y la solicitud POST /api/items <fallo>
    # Pasos
    Cuando pulsa "item-save-btn"
    # Resultado esperado
    Entonces "item-error-msg" muestra "No se pudo completar la solicitud. Inténtalo de nuevo"
    Y el modal sigue abierto y conserva lo escrito
    Y "item-save-btn" vuelve a estar habilitado

    # Datos de entrada
    Ejemplos:
      | fallo                       | caso         |
      | responde con el código 500  | error 500    |
      | falla por falta de conexión | sin conexión |

  # ID: TC-RF02-03-012
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF02-03-012 @CA-09 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Descartar al seleccionarlo un archivo no permitido: <caso>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando elige en "item-image-input" <archivo>
    # Resultado esperado
    Entonces el archivo se descarta al instante y no queda seleccionado
    Y "item-error-msg" muestra "<mensaje>"
    Y no se envía ninguna solicitud POST /api/items

    # Datos de entrada
    Ejemplos:
      | archivo                   | mensaje                            | caso            |
      | "foto.gif"                | Formato de imagen no soportado     | GIF             |
      | "foto.bmp"                | Formato de imagen no soportado     | BMP             |
      | "foto.svg"                | Formato de imagen no soportado     | SVG             |
      | "manual.pdf"              | Formato de imagen no soportado     | PDF             |
      | "foto" sin extensión      | Formato de imagen no soportado     | sin extensión   |
      | un PNG de 5242881 bytes   | La imagen supera el máximo de 5 MB | 1 byte de más   |
      | un PNG de 20971520 bytes  | La imagen supera el máximo de 5 MB | 20 MB           |

  # ID: TC-RF02-03-013
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF02-03-013 @CA-15 @happy-path @ui @regresion @riesgo-medio
  Escenario: Guardar con el placeholder después de un archivo descartado
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    Y completó los datos base
    Y eligió "foto.gif", que se descartó
    # Pasos
    Cuando pulsa "item-save-btn"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "image_url" en la respuesta es "/static/placeholder.png"
