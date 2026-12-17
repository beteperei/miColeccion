# language: es
# Módulos: RF-01, RF-03
@REGRESION @E2E @FLU-01
Característica: Alta de cuenta, inicio de sesión y acceso al dashboard

  # ID: TC-REG-FLU01-001
  # Criterios: HU-RF01-01 CA-10; HU-RF01-03 CA-01; HU-RF01-02 CA-05; HU-RF03-04 CA-08
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-REG-FLU01-001 @e2e @smoke @happy-path @regresion @riesgo-alto @RF-01 @RF-03 @CA-10 @CA-01 @CA-05 @CA-08
  Escenario: Registrar una cuenta, cerrar sesión e iniciar sesión llega al dashboard vacío
    # Precondiciones
    Dado que no existen usuarios en el sistema
    # Pasos
    Cuando el visitante abre /register y registra los datos:
      # Datos de entrada
      | auth-username-input | ana_01          |
      | auth-email-input    | ana@example.com |
      | auth-password-input | Clave123        |
    Y pulsa "btn-logout" en /dashboard
    Y abre /login e inicia sesión con email "ana@example.com" y password "Clave123"
    # Resultado esperado
    Entonces tras el registro el navegador muestra /dashboard y "access_token" existe en localStorage
    Y tras cerrar sesión el navegador muestra /login y "access_token" no existe en localStorage
    Y tras iniciar sesión el navegador muestra /dashboard
    Y "dashboard-empty-state" muestra "Aún no tienes ítems"
    Y "metric-total-items" muestra "0" y "metric-total-investment" muestra "S/ 0.00"

  # ID: TC-REG-FLU01-002
  # Criterios: HU-RF01-01 CA-11; HU-RF01-02 CA-05
  # Tipo: Negativo
  # Técnica: Partición de equivalencia
  @TC-REG-FLU01-002 @e2e @negativo @regresion @riesgo-alto @RF-01 @RF-03 @CA-11 @CA-05
  Escenario: Rechazar un registro duplicado y conservar la cuenta original operativa
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y password "Clave123"
    # Pasos
    Cuando el visitante abre /register y envía el formulario con:
      # Datos de entrada
      | auth-username-input | ana_01           |
      | auth-email-input    | otra@example.com |
      | auth-password-input | Clave123         |
    Y abre /login e inicia sesión con email "ana@example.com" y password "Clave123"
    # Resultado esperado
    Entonces "auth-error-msg" muestra "El nombre de usuario ya está registrado" y el navegador permanece en /register
    Y el inicio de sesión de la cuenta original lleva a /dashboard
    Y no se puede iniciar sesión con el email "otra@example.com"

  # ID: TC-REG-FLU01-003
  # Criterios: HU-RF01-02 CA-06; HU-RF03-04 CA-02
  # Tipo: Negativo
  # Técnica: Tabla de decisión
  @TC-REG-FLU01-003 @e2e @negativo @regresion @riesgo-alto @RF-01 @RF-03 @CA-06 @CA-02
  Esquema del escenario: Rechazar credenciales incorrectas sin dar acceso al dashboard
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y password "Clave123"
    # Pasos
    Cuando el visitante abre /login e inicia sesión con email "<email>" y password "<password>"
    Y luego abre /dashboard
    # Resultado esperado
    Entonces "auth-error-msg" muestra "Credenciales incorrectas"
    Y al abrir /dashboard el navegador muestra /login

    Ejemplos:
      # Datos de entrada
      | email             | password   |
      | ana@example.com   | Incorrecta |
      | ana@example.com   | clave123   |
      | nadie@example.com | Clave123   |

  # ID: TC-REG-FLU01-004
  # Criterios: HU-RF01-01 CA-04, CA-10, CA-12
  # Tipo: Límite
  # Técnica: Análisis de valores límite
  @TC-REG-FLU01-004 @e2e @edge-case @regresion @riesgo-medio @RF-01 @RF-03 @CA-04 @CA-10 @CA-12
  Esquema del escenario: Registrar usernames en el límite de longitud y acceder al dashboard
    # Precondiciones
    Dado que no existen usuarios en el sistema
    # Pasos
    Cuando el visitante registra por /register el username "<username>" con email "<email>" y password "Clave123"
    # Resultado esperado
    Entonces el navegador muestra /dashboard
    Y "btn-view-showcase" lleva a /showcase/<username>

    Ejemplos:
      # Datos de entrada
      | username                       | email         |
      | abc                            | abc@mail.com  |
      | abcdefghijklmnopqrstuvwxyz1234 | larga@mail.com |
