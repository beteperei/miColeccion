# language: es
# Los ítems de las precondiciones se crean con POST /api/items y el token del dueño. Salvo que se indique otra cosa:
# category "Figuras", cost_price "1.00", quantity "1", is_public "false", sin descripción ni imagen.
# "N ítems numerados" son "Item 01" a "Item N" (dos dígitos), por lo que su orden alfabético es el numérico.
# "Tarjetas" son los elementos "private-item-card-{id}". Las solicitudes a GET /api/items se observan en la red del navegador.
@RF03 @HU-RF03-01
Característica: Listar los ítems propios

  Antecedentes:
    Dado que los datos se reiniciaron con POST /api/test/reset
    Y existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" tiene una sesión iniciada

  # ID: TC-RF03-01-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF03-01-001 @CA-01 @CA-05 @happy-path @ui @smoke @riesgo-alto
  Escenario: Mostrar los ítems públicos y privados del usuario
    # Precondiciones
    Dado que "ana_01" tiene el ítem público "Goku SSJ" y el ítem privado "Vegeta"
    # Pasos
    Cuando abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestran exactamente 2 tarjetas, la de "Goku SSJ" y la de "Vegeta"

  # ID: TC-RF03-01-002
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF03-01-002 @CA-02 @negativo @ui @smoke @riesgo-alto
  Escenario: Ocultar los ítems de otro usuario
    # Precondiciones
    Dado que "ana_01" tiene los ítems "Goku SSJ" y "Vegeta"
    Y que "beto_02" tiene los ítems "Naruto", "Luffy" y "Zoro", uno de ellos público
    # Pasos
    Cuando abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestran exactamente 2 tarjetas, las de "Goku SSJ" y "Vegeta"
    Y la respuesta de GET /api/items no contiene "Naruto", "Luffy" ni "Zoro"

  # ID: TC-RF03-01-003
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF03-01-003 @CA-03 @edge-case @ui @regresion @riesgo-medio
  Escenario: Mostrar el inventario vacío aunque otro usuario tenga ítems
    # Precondiciones
    Dado que "ana_01" no tiene ítems y "beto_02" tiene 3 ítems
    # Pasos
    Cuando abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces no se muestra ninguna tarjeta
    Y "dashboard-empty-state" muestra "Aún no tienes ítems"

  # ID: TC-RF03-01-004
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF03-01-004 @CA-04 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Rechazar el acceso al inventario con un token no válido
    # Precondiciones
    Dado que "ana_01" tiene el ítem "Goku SSJ"
    Y que <alteracion>
    # Pasos
    Cuando abre "/dashboard"
    # Resultado esperado
    Entonces el navegador muestra "/login"
    Y la clave "access_token" no existe en localStorage
    Y no se muestra ninguna tarjeta

    # Datos de entrada
    Ejemplos:
      | alteracion                                                         |
      | el token guardado se reemplazó por el texto "abc"                  |
      | el token guardado tiene el "exp" en el pasado                      |
      | el token guardado está firmado con otra clave y su "exp" es futuro |
      | "ana_01" se marcó con is_active false en la base de datos          |

  # ID: TC-RF03-01-005
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF03-01-005 @CA-06 @happy-path @ui @regresion @riesgo-medio
  Escenario: Ordenar las tarjetas sin distinguir mayúsculas ni tildes
    # Precondiciones
    Dado que "ana_01" registró, en este orden, "casa", "Botón", "árbol", "Ñandú", "Oso" y "Casa"
    # Pasos
    Cuando abre "/dashboard"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces las tarjetas aparecen en el orden "árbol", "Botón", "casa", "Casa", "Ñandú", "Oso"

  # ID: TC-RF03-01-006
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF03-01-006 @CA-07 @CA-09 @edge-case @ui @regresion @riesgo-medio
  Escenario: Repartir 12 ítems en páginas de 10 por defecto
    # Precondiciones
    Dado que "ana_01" tiene 12 ítems numerados
    Y abrió "/dashboard", que muestra de "Item 01" a "Item 10"
    # Pasos
    Cuando pulsa "btn-next-page"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestran solo las tarjetas de "Item 11" e "Item 12"
    Y la solicitud GET /api/items pide page 2 y limit 10

  # ID: TC-RF03-01-007
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF03-01-007 @CA-08 @happy-path @ui @regresion @riesgo-medio
  Esquema del escenario: Mostrar tantas tarjetas como el tamaño de página elegido
    # Precondiciones
    Dado que "ana_01" tiene 60 ítems numerados
    Y "ana_01" está en "/dashboard" con un tamaño de página distinto de <limit>
    # Pasos
    Cuando elige <limit> en "page-size-select"
    # Resultado esperado
    Entonces se muestran <limit> tarjetas, de "Item 01" a "<ultimo>"
    Y la respuesta de GET /api/items tiene "limit" <limit>

    # Datos de entrada
    Ejemplos:
      | limit | ultimo  |
      | 5     | Item 05 |
      | 10    | Item 10 |
      | 25    | Item 25 |
      | 50    | Item 50 |
