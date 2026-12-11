# language: es
# En las tablas de datos, las comillas dobles delimitan el valor y no se escriben: conservan los espacios; "" es un campo vacío.
@RF01 @HU-RF01-02
Característica: Iniciar sesión con email y contraseña

  Antecedentes:
    Dado que los datos se reiniciaron con POST /api/test/reset

  # ID: TC-RF01-02-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF01-02-001 @CA-01 @CA-05 @happy-path @ui @smoke @riesgo-alto
  Escenario: Iniciar sesión con credenciales correctas
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y el visitante sin sesión está en "/login"
    # Pasos
    Cuando envía el formulario de inicio de sesión con los datos:
      # Datos de entrada
      | auth-email-input    | ana@example.com |
      | auth-password-input | Clave123        |
    # Resultado esperado
    Entonces se muestra la ruta "/dashboard"
    Y localStorage tiene un valor en la clave "access_token"
    Y se muestra el elemento "btn-logout"

  # ID: TC-RF01-02-002
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF01-02-002 @CA-02 @happy-path @ui @regresion @riesgo-alto
  Escenario: Verificar el contenido y la vigencia del token guardado al iniciar sesión
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y el visitante sin sesión está en "/login"
    # Pasos
    Cuando envía el formulario de inicio de sesión con los datos:
      # Datos de entrada
      | auth-email-input    | ana@example.com |
      | auth-password-input | Clave123        |
    # Resultado esperado
    Entonces el valor de "access_token" en localStorage es un JWT con algoritmo "HS256" y firma verificable con JWT_SECRET
    Y su payload tiene "username" igual a "ana_01" y "user_id" numérico igual al id de "ana_01"
    Y su "exp" está 24 horas después del momento del envío, con una tolerancia de 60 segundos

  # ID: TC-RF01-02-003
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-RF01-02-003 @CA-03 @CA-06 @negativo @ui @smoke @riesgo-alto
  Esquema del escenario: Rechazar credenciales incorrectas con el mismo mensaje: <caso>
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y el visitante sin sesión está en "/login"
    # Pasos
    Cuando envía el formulario de inicio de sesión con los datos:
      # Datos de entrada
      | auth-email-input    | <email>    |
      | auth-password-input | <password> |
    # Resultado esperado
    Entonces "auth-error-msg" muestra el texto "Credenciales incorrectas"
    Y se muestra la ruta "/login"
    Y localStorage no tiene la clave "access_token"

    # Datos de entrada
    Ejemplos:
      | email             | password    | caso                             |
      | ana@example.com   | Incorrecta  | email existe, contraseña errónea |
      | ana@example.com   | clave123    | contraseña con otras mayúsculas  |
      | ana@example.com   | "Clave123 " | contraseña con un espacio final  |
      | nadie@example.com | Clave123    | email inexistente                |
      | nadie@example.com | Incorrecta  | ambos erróneos                   |
      | ana@example.com   | ' OR '1'='1 | inyección SQL en la contraseña   |

  # ID: TC-RF01-02-004
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-RF01-02-004 @CA-04 @CA-14 @negativo @ui @regresion @riesgo-medio
  Esquema del escenario: Indicar el primer campo inválido del inicio de sesión: <caso>
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y el visitante sin sesión está en "/login"
    # Pasos
    Cuando envía el formulario de inicio de sesión con los datos:
      # Datos de entrada
      | auth-email-input    | <email>    |
      | auth-password-input | <password> |
    # Resultado esperado
    Entonces "auth-error-msg" muestra el texto "<mensaje>"
    Y se muestra la ruta "/login"
    Y localStorage no tiene la clave "access_token"

    # Datos de entrada
    Ejemplos:
      | email           | password | mensaje                    | caso              |
      | ana@            | Clave123 | Revisa el campo email      | email mal formado |
      | ""              | Clave123 | Revisa el campo email      | email vacío       |
      | ana@example.com | ""       | Revisa el campo contraseña | contraseña vacía  |
      | ""              | ""       | Revisa el campo email      | ambos vacíos      |
      | ana             | ""       | Revisa el campo email      | ambos inválidos   |

  # ID: TC-RF01-02-005
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF01-02-005 @CA-10 @edge-case @ui @regresion @riesgo-alto
  Esquema del escenario: Rechazar como credencial incorrecta una contraseña fuera de los límites del registro: <caso>
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y el visitante sin sesión está en "/login"
    # Pasos
    Cuando envía el formulario de inicio de sesión con los datos:
      # Datos de entrada
      | auth-email-input    | ana@example.com |
      | auth-password-input | <password>      |
    # Resultado esperado
    Entonces "auth-error-msg" muestra el texto "Credenciales incorrectas"
    Y se muestra la ruta "/login"
    Y localStorage no tiene la clave "access_token"

    # Datos de entrada
    Ejemplos:
      | password                                                                  | caso         |
      | a                                                                         | 1 carácter   |
      | abcdefg                                                                   | 7 caracteres |
      | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa | 73 bytes     |

  # ID: TC-RF01-02-006
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF01-02-006 @CA-11 @edge-case @ui @regresion @riesgo-alto
  Escenario: Rechazar una contraseña cuyos primeros 72 bytes coinciden con la real
    # Precondiciones
    Dado que existe el usuario con email "larga@example.com" y contraseña "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
    Y el visitante sin sesión está en "/login"
    # Pasos
    Cuando envía el formulario de inicio de sesión con los datos:
      # Datos de entrada
      | auth-email-input    | larga@example.com                                                         |
      | auth-password-input | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa |
    # Resultado esperado
    Entonces "auth-error-msg" muestra el texto "Credenciales incorrectas"
    Y se muestra la ruta "/login"
    Y localStorage no tiene la clave "access_token"

  # ID: TC-RF01-02-007
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF01-02-007 @CA-09 @CA-12 @happy-path @ui @regresion @riesgo-medio
  Esquema del escenario: Iniciar sesión con variantes del email registrado: <caso>
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y el visitante sin sesión está en "/login"
    # Pasos
    Cuando envía el formulario de inicio de sesión con los datos:
      # Datos de entrada
      | auth-email-input    | <email>  |
      | auth-password-input | Clave123 |
    # Resultado esperado
    Entonces se muestra la ruta "/dashboard"

    # Datos de entrada
    Ejemplos:
      | email                 | caso                         |
      | ANA@Example.com       | con mayúsculas               |
      | "  ana@example.com  " | con espacios en los extremos |

  # ID: TC-RF01-02-008
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF01-02-008 @CA-05 @happy-path @ui @regresion @riesgo-medio
  Escenario: Permitir el acceso tras varios intentos fallidos
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y se hicieron 10 intentos fallidos seguidos de inicio de sesión para "ana@example.com"
    Y el visitante sin sesión está en "/login"
    # Pasos
    Cuando envía el formulario de inicio de sesión con los datos:
      # Datos de entrada
      | auth-email-input    | ana@example.com |
      | auth-password-input | Clave123        |
    # Resultado esperado
    Entonces se muestra la ruta "/dashboard"

  # ID: TC-RF01-02-009
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF01-02-009 @CA-07 @happy-path @ui @regresion @riesgo-medio
  Esquema del escenario: Redirigir al dashboard a un usuario con sesión que entra a <ruta>
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" inició sesión y está en "/dashboard"
    # Pasos
    Cuando entra a "<ruta>"
    # Resultado esperado
    Entonces se muestra la ruta "/dashboard"

    # Datos de entrada
    Ejemplos:
      | ruta      |
      | /login    |
      | /register |

  # ID: TC-RF01-02-010
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-RF01-02-010 @CA-13 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Tratar como sin sesión un token no válido al entrar a <ruta>: <caso>
    # Precondiciones
    Dado que localStorage tiene en "access_token" <valor>
    # Pasos
    Cuando entra a "<ruta>"
    # Resultado esperado
    Entonces se muestra la ruta "<ruta>"
    Y localStorage no tiene la clave "access_token"

    # Datos de entrada
    Ejemplos:
      | ruta      | valor                                  | caso     |
      | /login    | un JWT con "exp" 1 minuto en el pasado | vencido  |
      | /register | un JWT con "exp" 1 minuto en el pasado | vencido  |
      | /login    | el texto "no-es-un-jwt"                | ilegible |
      | /register | el texto "no-es-un-jwt"                | ilegible |

  # ID: TC-RF01-02-011
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF01-02-011 @CA-08 @happy-path @ui @regresion @riesgo-bajo
  Escenario: Navegar del inicio de sesión al registro
    # Precondiciones
    Dado que el visitante sin sesión está en "/login"
    # Pasos
    Cuando pulsa el enlace a registro
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestra la ruta "/register"

  # ID: TC-RF01-02-012
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF01-02-012 @CA-16 @negativo @ui @regresion @riesgo-medio
  Esquema del escenario: Informar un fallo al iniciar sesión: <caso>
    # Precondiciones
    Dado que el visitante sin sesión está en "/login"
    Y la solicitud a la API <fallo>
    # Pasos
    Cuando envía el formulario de inicio de sesión con los datos:
      # Datos de entrada
      | auth-email-input    | ana@example.com |
      | auth-password-input | Clave123        |
    # Resultado esperado
    Entonces "auth-error-msg" muestra el texto "No se pudo completar la solicitud. Inténtalo de nuevo"
    Y se muestra la ruta "/login"
    Y los campos del formulario conservan los datos enviados
    Y "auth-submit-btn" está habilitado
    Y localStorage no tiene la clave "access_token"

    # Datos de entrada
    Ejemplos:
      | fallo                       | caso               |
      | responde con el código 500  | error del servidor |
      | falla por falta de conexión | sin conexión       |

  # ID: TC-RF01-02-013
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF01-02-013 @CA-15 @negativo @ui @regresion @riesgo-medio
  Escenario: Enviar una sola solicitud al pulsar dos veces el botón de inicio de sesión
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y el visitante sin sesión está en "/login"
    Y la respuesta de la API demora 2 segundos
    Y el formulario tiene email "ana@example.com" y contraseña "Clave123"
    # Pasos
    Cuando hace doble clic en "auth-submit-btn"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "auth-submit-btn" está deshabilitado mientras se espera la respuesta
    Y el navegador envía una sola solicitud a la API
    Y no se muestra el elemento "auth-error-msg"
    Y se muestra la ruta "/dashboard"

  # ID: TC-RF01-02-014
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF01-02-014 @CA-17 @negativo @ui @regresion @riesgo-bajo
  Esquema del escenario: Rechazar en el inicio de sesión un email con caracteres no ASCII: <caso>
    # Precondiciones
    Dado que el visitante sin sesión está en "/login"
    # Pasos
    Cuando envía el formulario de inicio de sesión con los datos:
      # Datos de entrada
      | auth-email-input    | <email>  |
      | auth-password-input | Clave123 |
    # Resultado esperado
    Entonces "auth-error-msg" muestra el texto "Revisa el campo email"
    Y se muestra la ruta "/login"
    Y localStorage no tiene la clave "access_token"

    # Datos de entrada
    Ejemplos:
      | email             | caso        |
      | ñandú@example.com | parte local |
      | ana@dominió.com   | dominio     |

  # ID: TC-RF01-02-015
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF01-02-015 @CA-18 @happy-path @ui @regresion @riesgo-medio
  Esquema del escenario: Mostrar el inicio de sesión en <caso> sin desbordamiento horizontal
    # Precondiciones
    Dado que el visitante no tiene sesión
    Y la ventana de Chromium mide <ancho> x <alto> píxeles
    # Pasos
    Cuando entra a "/login"
    # Resultado esperado
    Entonces el ancho desplazable del documento no supera el ancho visible

    # Datos de entrada
    Ejemplos:
      | ancho | alto | caso    |
      | 1920  | 1080 | desktop |
      | 375   | 812  | móvil   |

  # ID: TC-RF01-02-016
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-RF01-02-016 @CA-19 @negativo @ui @regresion @riesgo-alto
  Escenario: Impedir el inicio de sesión de un usuario inactivo
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" se desactivó en la base de datos (is_active = false)
    Y el visitante sin sesión está en "/login"
    # Pasos
    Cuando envía el formulario de inicio de sesión con los datos:
      # Datos de entrada
      | auth-email-input    | ana@example.com  |
      | auth-password-input | Clave123         |
    # Resultado esperado
    Entonces "auth-error-msg" muestra "Credenciales incorrectas"
    Y se mantiene la ruta "/login"
    Y localStorage no tiene la clave "access_token"
