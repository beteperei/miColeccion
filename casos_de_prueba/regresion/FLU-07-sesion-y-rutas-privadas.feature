# language: es
# Módulos: RF-01, RF-03, RF-05
@REGRESION @E2E @FLU-07
Característica: Sesión y acceso a rutas privadas

  # ID: TC-REG-FLU07-001
  # Criterios: HU-RF01-03 CA-03; HU-RF03-04 CA-02
  # Tipo: Negativo
  # Técnica: Partición de equivalencia
  @TC-REG-FLU07-001 @e2e @negativo @regresion @riesgo-alto @RF-01 @RF-03 @CA-03 @CA-02
  Esquema del escenario: Acceder a /dashboard sin sesión válida redirige a /login
    # Precondiciones
    Dado que existe el usuario "ana_01" y localStorage <estado>
    # Pasos
    Cuando el visitante abre /dashboard
    # Resultado esperado
    Entonces el navegador muestra /login
    Y no queda ningún valor en la clave "access_token"

    Ejemplos:
      # Datos de entrada
      | estado                                             |
      | no tiene la clave "access_token"                   |
      | tiene en "access_token" un token vencido           |
      | tiene en "access_token" un valor que no es un JWT  |

  # ID: TC-REG-FLU07-002
  # Criterios: HU-RF01-03 CA-01, CA-02; HU-RF03-04 CA-01
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-REG-FLU07-002 @e2e @negativo @regresion @riesgo-alto @RF-01 @RF-03 @CA-01 @CA-02
  Escenario: Tras cerrar sesión no se accede al dashboard y un nuevo inicio de sesión recupera los datos
    # Precondiciones
    Dado que "ana_01" tiene un ítem "Goku" y una sesión iniciada en /dashboard
    # Pasos
    Cuando pulsa "btn-logout"
    Y abre /dashboard
    Y inicia sesión por /login con email "ana@example.com" y password "Clave123"
    # Resultado esperado
    Entonces tras cerrar sesión "access_token" no existe y el navegador muestra /login
    Y /dashboard redirige a /login
    Y tras iniciar sesión se muestra la tarjeta de "Goku" y "metric-total-items" "1"

  # ID: TC-REG-FLU07-003
  # Criterios: HU-RF01-02 CA-07
  # Tipo: Positivo
  # Técnica: Tabla de decisión
  @TC-REG-FLU07-003 @e2e @happy-path @regresion @riesgo-medio @RF-01 @RF-03 @CA-07
  Esquema del escenario: Un usuario con sesión es redirigido al dashboard desde /login y /register
    # Precondiciones
    Dado que "ana_01" tiene una sesión iniciada
    # Pasos
    Cuando entra a la ruta <ruta>
    # Resultado esperado
    Entonces el navegador muestra /dashboard

    Ejemplos:
      # Datos de entrada
      | ruta      |
      | /login    |
      | /register |

  # ID: TC-REG-FLU07-004
  # Criterios: HU-RF03-04 CA-11
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-REG-FLU07-004 @e2e @negativo @regresion @riesgo-alto @RF-01 @RF-03 @CA-11
  Escenario: Si la API rechaza con 401 el token guardado se cierra la sesión
    # Precondiciones
    Dado que "ana_01" tiene una sesión iniciada y la API responde 401 a GET /api/items
    # Pasos
    Cuando abre /dashboard
    # Resultado esperado
    Entonces la clave "access_token" se borra de localStorage
    Y el navegador muestra /login

  # ID: TC-REG-FLU07-005
  # Criterios: HU-RF05-03 CA-01; HU-RF03-04 CA-02
  # Tipo: Positivo
  # Técnica: Partición de equivalencia
  @TC-REG-FLU07-005 @e2e @happy-path @regresion @riesgo-medio @RF-01 @RF-03 @RF-05 @CA-01 @CA-02
  Escenario: La vitrina es pública pero el dashboard es privado para el mismo visitante sin sesión
    # Precondiciones
    Dado que "ana_01" tiene un ítem público y el visitante no tiene sesión
    # Pasos
    Cuando el visitante abre /showcase/ana_01
    Y abre /dashboard
    # Resultado esperado
    Entonces /showcase/ana_01 se muestra sin redirección y "showcase-header-username" muestra "ana_01"
    Y /dashboard redirige a /login
