# language: es
# En las tablas, las comillas dobles delimitan el valor y no se escriben: conservan los espacios; "" es un campo vacío.
# "Datos base": item-name-input "Goku SSJ", item-category-select "Figuras", item-price-input "45.50"; item-desc-input vacío,
# item-quantity-input "1", item-public-toggle desactivado y sin archivo. Una fila de datos reemplaza solo el campo que nombra.
# Las respuestas de POST /api/items y las solicitudes se observan en la red del navegador.
@RF02 @HU-RF02-02
Característica: Adjuntar una fotografía al registrar un ítem

  Antecedentes:
    Dado que los datos se reiniciaron con POST /api/test/reset
    Y existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" inició sesión y está en "/dashboard"

  # ID: TC-RF02-02-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF02-02-001 @CA-01 @happy-path @ui @smoke @riesgo-alto
  Esquema del escenario: Adjuntar una imagen en formato permitido: <archivo>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base y en item-image-input el archivo "<archivo>", un <contenido> real de 1 MB
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "image_url" es "/static/" seguido de un UUID y la extensión, sin el nombre original
    Y GET de "image_url" responde 200 con bytes idénticos a los del archivo enviado
    Y el archivo existe en /uploads

    # Datos de entrada
    Ejemplos:
      | archivo         | contenido |
      | foto.jpg        | JPEG      |
      | foto.jpeg       | JPEG      |
      | foto.png        | PNG       |
      | foto.webp       | WebP      |
      | FOTO.JPG        | JPEG      |
      | foto.Png        | PNG       |
      | mi foto ñ 🎴.png | PNG       |

  # ID: TC-RF02-02-002
  # Tipo: Positivo
  # Técnica: Predicción de errores
  @TC-RF02-02-002 @CA-02 @happy-path @ui @regresion @riesgo-alto
  Escenario: Generar nombres distintos para dos archivos con el mismo nombre
    # Precondiciones
    Dado que "ana_01" ya registró un ítem con un PNG llamado "foto.png"
    Y el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base y en item-image-input otro PNG distinto llamado "foto.png"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "image_url" es distinta de la del primer ítem
    Y cada "image_url" entrega su propio archivo

  # ID: TC-RF02-02-003
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF02-02-003 @CA-03 @happy-path @ui @regresion @riesgo-medio
  Escenario: Asignar el placeholder a un ítem sin imagen
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base y sin archivo
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "image_url" es "/static/placeholder.png"
    Y GET de "image_url" responde 200

  # ID: TC-RF02-02-004
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF02-02-004 @CA-04 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Rechazar una extensión no permitida: <archivo>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base y en item-image-input el archivo "<archivo>" de 1 KB
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 400
    Y "item-error-msg" muestra "Formato de imagen no soportado"
    Y el modal sigue abierto y conserva lo escrito
    Y no se muestra "item-success-msg"
    Y no se agrega ningún archivo en /uploads

    # Datos de entrada
    Ejemplos:
      | archivo    |
      | foto.gif   |
      | foto.bmp   |
      | foto.svg   |
      | manual.pdf |
      | foto       |

  # ID: TC-RF02-02-005
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF02-02-005 @CA-05 @edge-case @ui @regresion @riesgo-alto
  Esquema del escenario: Aceptar una imagen de <bytes> bytes
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base y en item-image-input un PNG de <bytes> bytes
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "image_url" es distinta de "/static/placeholder.png"

    # Datos de entrada
    Ejemplos:
      | bytes   |
      | 5242879 |
      | 5242880 |

  # ID: TC-RF02-02-006
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF02-02-006 @CA-05 @CA-09 @edge-case @ui @regresion @riesgo-alto
  Esquema del escenario: Rechazar una imagen que supera el máximo: <caso>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base y en item-image-input un PNG de <bytes> bytes
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 400
    Y "item-error-msg" muestra "La imagen supera el máximo de 5 MB"
    Y el modal sigue abierto y conserva lo escrito
    Y no se muestra "item-success-msg"
    Y no se agrega ningún archivo en /uploads

    # Datos de entrada
    Ejemplos:
      | bytes    | caso          |
      | 5242881  | 1 byte de más |
      | 20971520 | 20 MB         |

  # ID: TC-RF02-02-007
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF02-02-007 @CA-08 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Rechazar un archivo cuyo contenido no corresponde a la extensión: <archivo> con <contenido>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base y en item-image-input el archivo "<archivo>" cuyo contenido es <contenido>
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 400
    Y "item-error-msg" muestra "Formato de imagen no soportado"
    Y el modal sigue abierto y conserva lo escrito
    Y no se muestra "item-success-msg"
    Y no se agrega ningún archivo en /uploads

    # Datos de entrada
    Ejemplos:
      | archivo   | contenido   |
      | foto.png  | texto plano |
      | foto.jpg  | PNG         |
      | foto.webp | GIF         |
      | foto.jpeg | HTML        |

  # ID: TC-RF02-02-008
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF02-02-008 @CA-07 @edge-case @ui @regresion @riesgo-medio
  Esquema del escenario: Tratar como sin imagen un archivo de 0 bytes: <archivo>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base y en item-image-input el archivo "<archivo>" de 0 bytes
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y "image_url" es "/static/placeholder.png"
    Y no se agrega ningún archivo en /uploads

    # Datos de entrada
    Ejemplos:
      | archivo  |
      | foto.png |
      | foto.gif |

  # ID: TC-RF02-02-009
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-RF02-02-009 @CA-06 @CA-10 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Aplicar la precedencia entre errores de campos y de imagen: precio <precio> y <archivo>
    # Precondiciones
    Dado que el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base, item-price-input "<precio>" y en item-image-input <archivo>
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código <codigo>
    Y "item-error-msg" muestra "<mensaje>"
    Y no se agrega ningún archivo en /uploads

    # Datos de entrada
    Ejemplos:
      | precio | archivo                 | codigo | mensaje                        |
      | 45.50  | un GIF                  | 400    | Formato de imagen no soportado |
      | -1     | un PNG de 1 MB          | 422    | Revisa el campo precio         |
      | -1     | un GIF                  | 422    | Revisa el campo precio         |
      | -1     | un PNG de 5242881 bytes | 422    | Revisa el campo precio         |

  # ID: TC-RF02-02-010
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF02-02-010 @CA-11 @happy-path @ui @regresion @riesgo-medio
  Escenario: Conservar los metadatos EXIF de la fotografía
    # Precondiciones
    Dado que "foto.jpg" es un JPEG con coordenadas GPS en sus metadatos EXIF
    Y el formulario de ítem está abierto con "btn-open-create-modal"
    # Pasos
    Cuando envía el formulario con los datos base y en item-image-input el archivo "foto.jpg"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de POST /api/items tiene el código 201
    Y "item-success-msg" muestra "Ítem guardado"
    Y GET de "image_url" entrega bytes idénticos, con las mismas coordenadas GPS

  # ID: TC-RF02-02-011
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF02-02-011 @CA-12 @happy-path @ui @regresion @riesgo-alto
  Escenario: Acceder sin sesión a la imagen de un ítem privado por su URL
    # Precondiciones
    Dado que "ana_01" registró un ítem privado con "foto.png"
    Y el visitante usa un navegador sin sesión
    # Pasos
    Cuando abre la "image_url" de ese ítem
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta tiene el código 200 y muestra la imagen
