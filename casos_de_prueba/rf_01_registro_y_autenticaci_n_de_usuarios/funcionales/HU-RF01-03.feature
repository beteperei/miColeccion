# language: es
# En las tablas de datos, las comillas dobles delimitan el valor y no se escriben: conservan los espacios; "" es un campo vacío.
@RF01 @HU-RF01-03
Característica: Cerrar sesión

  Antecedentes:
    Dado que los datos se reiniciaron con POST /api/test/reset

  # ID: TC-RF01-03-001
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF01-03-001 @CA-01 @happy-path @ui @smoke @riesgo-alto
  Escenario: Cerrar la sesión desde el dashboard
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" inició sesión y está en "/dashboard"
    # Pasos
    Cuando pulsa "btn-logout"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestra la ruta "/login"
    Y localStorage no tiene la clave "access_token"

  # ID: TC-RF01-03-002
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-RF01-03-002 @CA-02 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Impedir el regreso al dashboard después de cerrar sesión: <accion>
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" inició sesión, estuvo en "/dashboard" y cerró sesión con "btn-logout"
    # Pasos
    Cuando <accion>
    # Resultado esperado
    Entonces se muestra la ruta "/login"
    Y localStorage no tiene la clave "access_token"

    # Datos de entrada
    Ejemplos:
      | accion                             |
      | entra a "/dashboard"               |
      | pulsa el botón Atrás del navegador |

  # ID: TC-RF01-03-003
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF01-03-003 @CA-03 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Redirigir al inicio de sesión al entrar al dashboard sin sesión válida: <caso>
    # Precondiciones
    Dado que localStorage <estado>
    # Pasos
    Cuando entra a "/dashboard"
    # Resultado esperado
    Entonces se muestra la ruta "/login"
    Y localStorage no tiene la clave "access_token"

    # Datos de entrada
    Ejemplos:
      | estado                                                         | caso      |
      | no tiene la clave "access_token"                               | sin token |
      | tiene en "access_token" un JWT con "exp" 1 minuto en el pasado | vencido   |
      | tiene en "access_token" el texto "no-es-un-jwt"                | ilegible  |

  # ID: TC-RF01-03-004
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF01-03-004 @CA-04 @happy-path @ui @regresion @riesgo-medio
  Esquema del escenario: Mostrar el dashboard provisional en <caso> sin desbordamiento horizontal
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" inició sesión
    Y la ventana de Chromium mide <ancho> x <alto> píxeles
    # Pasos
    Cuando entra a "/dashboard"
    # Resultado esperado
    Entonces el ancho desplazable del documento no supera el ancho visible

    # Datos de entrada
    Ejemplos:
      | ancho | alto | caso    |
      | 1920  | 1080 | desktop |
      | 375   | 812  | móvil   |
