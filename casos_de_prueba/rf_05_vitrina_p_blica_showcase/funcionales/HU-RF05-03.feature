# language: es
# En las tablas, las comillas dobles delimitan el valor y no se escriben: conservan los espacios; "" es un campo vacío.
# "Ítem público 7": ítem 7 de "ana_01" con name "Goku", category "Figuras", description "Edición limitada", cost_price 50.00, quantity 4, is_public true y la imagen placeholder; se crea con POST /api/items.
# "Ítem privado 8": ítem 8 de "ana_01" con name "Secreto", cost_price 10.00 e is_public false.
# El visitante no tiene sesión (sin token en el navegador). Los usuarios y los ítems masivos se crean con POST /api/test/seed y POST /api/items.
@RF05 @HU-RF05-03
Característica: Ver la vitrina pública en /showcase/{username}

  Antecedentes:
    Dado que los datos se reiniciaron con POST /api/test/reset
    Y existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123", con show_quantity true
    Y "ana_01" tiene el ítem público 7 y el ítem privado 8
    Y el visitante no tiene sesión iniciada

  # ID: TC-RF05-03-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF05-03-001 @CA-01 @happy-path @ui @smoke @riesgo-alto
  Escenario: Abrir la vitrina sin sesión sin redirigir a /login
    # Precondiciones
    Dado que el visitante está en "/"
    # Pasos
    Cuando abre "/showcase/ana_01"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestra la ruta "/showcase/ana_01"
    Y "showcase-header-username" muestra "ana_01"

  # ID: TC-RF05-03-002
  # Tipo: Positivo
  # Técnica: Tabla de Decisión
  @TC-RF05-03-002 @CA-02 @happy-path @ui @smoke @riesgo-alto
  Escenario: Mostrar solo las tarjetas de ítems públicos
    # Precondiciones
    Dado que "ana_01" tiene el ítem público 7 y el ítem privado 8
    # Pasos
    Cuando abre "/showcase/ana_01"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces existe "showcase-item-card-7"
    Y no existe "showcase-item-card-8"

  # ID: TC-RF05-03-003
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF05-03-003 @CA-03 @happy-path @ui @regresion @riesgo-medio
  Escenario: Mostrar foto, nombre, categoría, descripción y cantidad en la tarjeta
    # Precondiciones
    Dado que show_quantity de "ana_01" vale true
    # Pasos
    Cuando abre "/showcase/ana_01"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "showcase-item-card-7" contiene "showcase-item-image-7"
    Y "showcase-item-name-7" muestra "Goku"
    Y "showcase-item-category-7" muestra "Figuras"
    Y "showcase-item-description-7" muestra "Edición limitada"
    Y "showcase-item-quantity-7" muestra "Cantidad: 4"

  # ID: TC-RF05-03-004
  # Tipo: Límite
  # Técnica: EP
  @TC-RF05-03-004 @CA-04 @edge-case @ui @regresion @riesgo-bajo
  Escenario: Omitir la descripción cuando es nula
    # Precondiciones
    Dado que "ana_01" tiene el ítem público 9 con name "Sin texto" y sin description
    # Pasos
    Cuando abre "/showcase/ana_01"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "showcase-item-card-9" no contiene "showcase-item-description-9"

  # ID: TC-RF05-03-005
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF05-03-005 @CA-05 @negativo @ui @smoke @riesgo-alto
  Escenario: No renderizar cost_price en la página
    # Precondiciones
    Dado que el ítem público 7 tiene cost_price 50.00
    # Pasos
    Cuando abre "/showcase/ana_01"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces el HTML de la página no contiene "50.00"
    Y el HTML de la página no contiene "cost_price"
    Y ninguna petición a "/api/showcase/ana_01" devuelve "cost_price"

  # ID: TC-RF05-03-006
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF05-03-006 @CA-06 @happy-path @ui @smoke @riesgo-medio
  Escenario: Mostrar el estado vacío cuando no hay ítems públicos
    # Precondiciones
    Dado que existe el usuario activo "sin_items" con solo un ítem privado
    # Pasos
    Cuando abre "/showcase/sin_items"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "showcase-empty-state" muestra "Este coleccionista aún no tiene ítems públicos"
    Y no existe "showcase-not-found"

  # ID: TC-RF05-03-007
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF05-03-007 @CA-07 @negativo @ui @smoke @riesgo-medio
  Esquema del escenario: Mostrar no encontrado para <caso>
    # Precondiciones
    Dado que no existe el usuario "<username>"
    # Pasos
    Cuando abre "/showcase/<username>"
    # Resultado esperado
    Entonces "showcase-not-found" muestra "Vitrina no encontrada"
    Y no existe "showcase-empty-state"

    # Datos de entrada
    Ejemplos:
      | username | caso                |
      | no_existe| usuario inexistente |
      | x        | formato inválido    |
      | ana-01   | formato inválido    |

  # ID: TC-RF05-03-008
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-RF05-03-008 @CA-08 @negativo @ui @regresion @riesgo-alto
  Escenario: Mostrar no encontrado para un usuario inactivo
    # Precondiciones
    Dado que "inactivo_01" tiene un ítem público y se marcó con is_active false en la base de datos
    # Pasos
    Cuando abre "/showcase/inactivo_01"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "showcase-not-found" muestra "Vitrina no encontrada"
    Y no existe ninguna tarjeta "showcase-item-card-{id}"

  # ID: TC-RF05-03-009
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF05-03-009 @CA-09 @happy-path @ui @regresion @riesgo-medio
  Escenario: Recorrer las páginas de una vitrina de 120 ítems
    # Precondiciones
    Dado que "ana_01" tiene 120 ítems públicos creados con POST /api/test/seed
    # Pasos
    Cuando abre "/showcase/ana_01"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestran 50 tarjetas
    Y "showcase-pagination-info" muestra "Página 1 de 3"
    Y "showcase-prev-page" está deshabilitado
    # Pasos
    Cuando pulsa "showcase-next-page"
    # Resultado esperado
    Entonces se muestran 50 tarjetas distintas de las de la página 1
    Y "showcase-pagination-info" muestra "Página 2 de 3"

  # ID: TC-RF05-03-010
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF05-03-010 @CA-10 @edge-case @ui @regresion @riesgo-medio
  Esquema del escenario: Mostrar los controles de paginación con <total> ítems públicos
    # Precondiciones
    Dado que "ana_01" tiene <total> ítems públicos
    # Pasos
    Cuando abre "/showcase/ana_01"
    # Resultado esperado
    Entonces los controles de paginación están <visibles>
    Y se muestran <tarjetas> tarjetas

    # Datos de entrada
    Ejemplos:
      | total | visibles   | tarjetas |
      | 1     | ocultos    | 1        |
      | 50    | ocultos    | 50       |
      | 51    | visibles   | 50       |

  # ID: TC-RF05-03-011
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF05-03-011 @CA-11 @happy-path @ui @regresion @riesgo-medio
  Esquema del escenario: Renderizar la vitrina sin desbordamiento ni solapamiento en <resolucion>
    # Precondiciones
    Dado que "ana_01" tiene 12 ítems públicos y el navegador es Chromium con resolución <resolucion>
    # Pasos
    Cuando abre "/showcase/ana_01"
    # Resultado esperado
    Entonces la página no tiene desbordamiento horizontal
    Y ninguna tarjeta se solapa con otra

    # Datos de entrada
    Ejemplos:
      | resolucion |
      | 1920x1080  |
      | 375x812    |

  # ID: TC-RF05-03-012
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF05-03-012 @CA-12 @happy-path @ui @regresion @riesgo-bajo
  Escenario: Mostrar Cargando mientras la API no responde
    # Precondiciones
    Dado que la petición GET /api/showcase/ana_01 se retrasa 3 segundos en la red del navegador
    # Pasos
    Cuando abre "/showcase/ana_01"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestra el texto "Cargando..."
    Y después se muestra "showcase-item-card-7"

  # ID: TC-RF05-03-013
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF05-03-013 @CA-13 @negativo @ui @regresion @riesgo-medio
  Esquema del escenario: Mostrar el error de carga ante <fallo>
    # Precondiciones
    Dado que la petición GET /api/showcase/ana_01 <fallo> en la red del navegador
    # Pasos
    Cuando abre "/showcase/ana_01"
    # Resultado esperado
    Entonces "showcase-error-msg" muestra "No se pudo completar la solicitud. Inténtalo de nuevo"
    Y no existe "showcase-not-found"

    # Datos de entrada
    Ejemplos:
      | fallo                       |
      | responde 500                |
      | se aborta sin conexión      |

  # ID: TC-RF05-03-014
  # Tipo: Positivo
  # Técnica: Tabla de Decisión
  @TC-RF05-03-014 @CA-14 @happy-path @ui @regresion @riesgo-medio
  Escenario: Ocultar la cantidad en todas las tarjetas cuando show_quantity es false
    # Precondiciones
    Dado que "ana_01" tiene 3 ítems públicos y show_quantity false
    # Pasos
    Cuando abre "/showcase/ana_01"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces ninguna tarjeta contiene "showcase-item-quantity-{id}"
    Y el texto "Cantidad" no aparece en la página

  # ID: TC-RF05-03-015
  # Tipo: Límite
  # Técnica: EP
  @TC-RF05-03-015 @CA-15 @edge-case @ui @regresion @riesgo-bajo
  Esquema del escenario: Normalizar el username de la URL "<ruta>"
    # Precondiciones
    Dado que existe el usuario activo "ana_01"
    # Pasos
    Cuando abre "<ruta>"
    # Resultado esperado
    Entonces "showcase-header-username" muestra "ana_01"

    # Datos de entrada
    Ejemplos:
      | ruta                  |
      | /showcase/ANA_01      |
      | /showcase/%20ana_01%20|

  # ID: TC-RF05-03-016
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF05-03-016 @CA-03 @negativo @ui @regresion @riesgo-alto
  Escenario: Mostrar como texto un nombre de ítem con HTML
    # Precondiciones
    Dado que "ana_01" tiene el ítem público 10 con name "<script>alert(1)</script>"
    # Pasos
    Cuando abre "/showcase/ana_01"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "showcase-item-name-10" muestra el texto literal "<script>alert(1)</script>"
    Y no se ejecuta ningún cuadro de diálogo
