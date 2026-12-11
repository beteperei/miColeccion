# language: es
# En las tablas, las comillas dobles delimitan el valor y no se escriben: conservan los espacios; "" es un valor vacío.
# "Datos válidos": name "Goku SSJ", category "Figuras", cost_price "45.50".
@RF02 @HU-RF02-02
Característica: Adjuntar una fotografía al registrar un ítem por API

  Antecedentes:
    Dado que existe el usuario "ana_01" y tiene un token válido
    Y no tiene ítems

  # ID: TC-API-RF02-02-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF02-02-001 @CA-01 @happy-path @api @smoke @riesgo-alto
  Esquema del escenario: Guardar una imagen <archivo>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y el archivo "<archivo>" de 1 MB con contenido <contenido>
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 201
    Y "image_url" es /static/<uuid>.<ext> y el archivo está en /uploads
    Y GET de "image_url" entrega los mismos bytes

    # Datos de entrada
    Ejemplos:
      | archivo | contenido |
      | foto.jpg | JPEG |
      | foto.jpeg | JPEG |
      | foto.png | PNG |
      | foto.webp | WebP |
      | FOTO.JPG | JPEG |
      | foto.Png | PNG |

  # ID: TC-API-RF02-02-002
  # Tipo: Positivo
  # Técnica: Predicción de errores
  @TC-API-RF02-02-002 @CA-02 @happy-path @api @regresion @riesgo-alto
  Escenario: Dar nombres distintos a archivos homónimos
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se registran dos ítems con archivos distintos llamados "foto.png"
      # Datos de entrada: dos PNG de distinto color
    # Resultado esperado
    Entonces los dos "image_url" son diferentes
    Y cada URL entrega su propio archivo

  # ID: TC-API-RF02-02-003
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF02-02-003 @CA-03 @happy-path @api @regresion @riesgo-medio
  Escenario: Asignar el placeholder sin imagen
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y sin el campo image
      # Datos de entrada: sin archivo
    # Resultado esperado
    Entonces la respuesta es 201
    Y "image_url" es "/static/placeholder.png", responde 200 y no hay archivos nuevos

  # ID: TC-API-RF02-02-004
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF02-02-004 @CA-04 @negativo @api @smoke @riesgo-alto
  Esquema del escenario: Rechazar la extensión de <archivo>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y el archivo "<archivo>"
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 400 y el cuerpo es {"detail": "Formato de imagen no soportado"}
    Y no se crea ningún ítem ni se guarda ningún archivo en /uploads

    # Datos de entrada
    Ejemplos:
      | archivo |
      | foto.gif |
      | foto.bmp |
      | foto.svg |
      | manual.pdf |
      | foto |

  # ID: TC-API-RF02-02-005
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF02-02-005 @CA-05 @edge-case @api @regresion @riesgo-alto
  Esquema del escenario: Validar el peso máximo: <peso>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y un PNG de <peso>
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es <codigo>
    Y solo con 201 se guarda el archivo y el ítem

    # Datos de entrada
    Ejemplos:
      | peso | codigo |
      | 5 242 880 bytes | 201 |
      | 5 242 881 bytes | 400 |
      | 20 MB | 400 |

  # ID: TC-API-RF02-02-006
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF02-02-006 @CA-09 @negativo @api @regresion @riesgo-medio
  Escenario: Informar el máximo de 5 MB
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y un PNG de 5 242 881 bytes
      # Datos de entrada: PNG de 5 242 881 bytes
    # Resultado esperado
    Entonces la respuesta es 400 y el cuerpo es {"detail": "La imagen supera el máximo de 5 MB"}
    Y no se crea ningún ítem ni se guarda ningún archivo en /uploads

  # ID: TC-API-RF02-02-007
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF02-02-007 @CA-06 @negativo @api @regresion @riesgo-alto
  Escenario: No guardar nada cuando un campo es inválido
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con una imagen válida y cost_price "-1"
      # Datos de entrada: PNG válido
    # Resultado esperado
    Entonces la respuesta es 422 e indica "cost_price"
    Y no se crea ningún ítem ni se guarda ningún archivo en /uploads

  # ID: TC-API-RF02-02-008
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF02-02-008 @CA-07 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: Tratar <archivo> de 0 bytes como sin imagen
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y el archivo "<archivo>" de 0 bytes
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 201
    Y "image_url" es "/static/placeholder.png" y no hay archivos nuevos

    # Datos de entrada
    Ejemplos:
      | archivo |
      | foto.png |
      | foto.gif |

  # ID: TC-API-RF02-02-009
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF02-02-009 @CA-08 @negativo @api @regresion @riesgo-alto
  Esquema del escenario: Rechazar <archivo> con contenido <contenido>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y el archivo "<archivo>" con contenido <contenido>
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 400 y el cuerpo es {"detail": "Formato de imagen no soportado"}
    Y no se crea ningún ítem ni se guarda ningún archivo en /uploads

    # Datos de entrada
    Ejemplos:
      | archivo | contenido |
      | foto.png | texto plano |
      | foto.jpg | PNG |
      | foto.webp | GIF |
      | foto.jpeg | HTML |
      | foto.png | PNG truncado |

  # ID: TC-API-RF02-02-010
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF02-02-010 @CA-10 @negativo @api @regresion @riesgo-medio
  Esquema del escenario: Priorizar los errores de campos sobre la imagen: <fallo>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con cost_price "-1" y un archivo con <fallo>
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 422 e indica "cost_price"
    Y no se crea ningún ítem ni se guarda ningún archivo en /uploads

    # Datos de entrada
    Ejemplos:
      | fallo |
      | formato no permitido |
      | peso de 5 242 881 bytes |

  # ID: TC-API-RF02-02-011
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF02-02-011 @CA-11 @happy-path @api @regresion @riesgo-medio
  Escenario: Conservar los metadatos EXIF
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y "foto.jpg" con coordenadas GPS en EXIF
      # Datos de entrada: JPEG con GPS
    # Resultado esperado
    Entonces la respuesta es 201
    Y el archivo entregado es idéntico byte a byte al enviado

  # ID: TC-API-RF02-02-012
  # Tipo: Positivo
  # Técnica: Predicción de errores
  @TC-API-RF02-02-012 @CA-12 @happy-path @api @regresion @riesgo-medio
  Escenario: Entregar sin token la imagen de un ítem privado
    # Precondiciones
    Dado que "ana_01" registró un ítem privado con imagen
    # Pasos
    Cuando se solicita GET de su "image_url" sin Authorization
      # Datos de entrada: URL del ítem
    # Resultado esperado
    Entonces la respuesta es 200 con el contenido de la imagen

  # ID: TC-API-RF02-02-013
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF02-02-013 @CA-13 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar por el puerto 5173 una imagen de <peso> <sesion>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST http://localhost:5173/api/items con un PNG de <peso> <sesion>
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es 400 y el cuerpo es {"detail": "La imagen supera el máximo de 5 MB"}
    Y no se crea ningún ítem ni se guarda ningún archivo en /uploads

    # Datos de entrada
    Ejemplos:
      | peso | sesion |
      | 6 MB | con token |
      | 30 MB | con token |
      | 30 MB | sin token |

  # ID: TC-API-RF02-02-014
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF02-02-014 @CA-14 @edge-case @api @regresion @riesgo-alto
  Esquema del escenario: Validar las dimensiones <ancho> x <alto>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y un PNG de menos de 5 MB y <ancho> x <alto> píxeles
      # Datos de entrada: tabla de ejemplos
    # Resultado esperado
    Entonces la respuesta es <codigo>
    Y solo con 201 se guarda el archivo y el ítem

    # Datos de entrada
    Ejemplos:
      | ancho | alto | codigo |
      | 5000 | 5000 | 201 |
      | 5001 | 5000 | 400 |

  # ID: TC-API-RF02-02-015
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF02-02-015 @CA-15 @negativo @api @regresion @riesgo-medio
  Escenario: Informar el rechazo por dimensiones como formato no soportado
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y un PNG de 5001 x 5000 píxeles
      # Datos de entrada: PNG de menos de 5 MB
    # Resultado esperado
    Entonces la respuesta es 400 y el cuerpo es {"detail": "Formato de imagen no soportado"}
    Y no se crea ningún ítem ni se guarda ningún archivo en /uploads

  # ID: TC-API-RF02-02-016
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF02-02-016 @CA-04 @negativo @api @regresion @riesgo-bajo
  Escenario: Rechazar un archivo con extensión y peso inválidos
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/items con datos válidos y el archivo "foto.gif" de 5 242 881 bytes
      # Datos de entrada: un archivo
    # Resultado esperado
    Entonces la respuesta es 400 con uno de los dos mensajes de imagen (el requerimiento no fija cuál)
    Y no se crea ningún ítem ni se guarda ningún archivo en /uploads
