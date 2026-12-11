# language: es
# En las tablas, las comillas dobles delimitan el valor y no se escriben: conservan los espacios; "" es un campo vacío.
@RF01 @HU-RF01-02
Característica: Iniciar sesión con email y contraseña por API

  Antecedentes:
    Dado que la base de datos solo tiene el usuario "ana_01" con email "ana@example.com" y password "Clave123"

  # ID: TC-API-RF01-02-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF01-02-001 @CA-01 @happy-path @api @smoke @riesgo-alto
  Escenario: Iniciar sesión con credenciales correctas
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/auth/login con:
      # Datos de entrada
      | email    | ana@example.com |
      | password | Clave123        |
    # Resultado esperado
    Entonces la respuesta es 200
    Y el cuerpo tiene solo "access_token", "token_type" "bearer" y "username" "ana_01"

  # ID: TC-API-RF01-02-002
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF01-02-002 @CA-02 @happy-path @api @regresion @riesgo-alto
  Escenario: Verificar la firma, el contenido y la vigencia del token del login
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/auth/login con las credenciales correctas
      # Datos de entrada: "ana@example.com" y "Clave123"
    # Resultado esperado
    Entonces "access_token" es un JWT con algoritmo "HS256" y firma verificable con JWT_SECRET
    Y su payload tiene "user_id" entero igual al id de "ana_01" y "username" "ana_01"
    Y su "exp" está 24 horas después del envío, con tolerancia de 60 segundos

  # ID: TC-API-RF01-02-003
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF01-02-003 @CA-03 @negativo @api @smoke @riesgo-alto
  Esquema del escenario: Rechazar credenciales incorrectas con el mismo cuerpo: <caso>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/auth/login con email "<email>" y password "<password>"
    # Resultado esperado
    Entonces la respuesta es 401 y el cuerpo es {"detail": "Credenciales incorrectas"}

    # Datos de entrada
    Ejemplos:
      | email             | password    | caso                             |
      | ana@example.com   | Incorrecta  | email existe, contraseña errónea |
      | ana@example.com   | clave123    | contraseña con otras mayúsculas  |
      | ana@example.com   | "Clave123 " | contraseña con un espacio final  |
      | nadie@example.com | Clave123    | email inexistente                |
      | nadie@example.com | Incorrecta  | ambos erróneos                   |
      | ana@example.com   | ' OR '1'='1 | inyección SQL en la contraseña   |

  # ID: TC-API-RF01-02-004
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF01-02-004 @CA-04 @negativo @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar un campo ausente, vacío o inválido: <campo> <condicion>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/auth/login con el campo "<campo>" <condicion>
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" es una lista que indica el campo "<campo>"

    # Datos de entrada
    Ejemplos:
      | campo    | condicion          |
      | email    | ausente            |
      | password | ausente            |
      | email    | vacío              |
      | password | vacío              |
      | email    | mal formado "ana@" |
      | email    | null               |
      | password | null               |
      | password | numérico           |

  # ID: TC-API-RF01-02-005
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF01-02-005 @CA-09 @CA-12 @happy-path @api @regresion @riesgo-medio
  Esquema del escenario: Iniciar sesión con variantes del email registrado: <caso>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/auth/login con email "<email>" y password "Clave123"
    # Resultado esperado
    Entonces la respuesta es 200 y "username" es "ana_01"

    # Datos de entrada
    Ejemplos:
      | email                 | caso                         |
      | ANA@Example.com       | con mayúsculas               |
      | "  ana@example.com  " | con espacios en los extremos |
      | "\tana@example.com\n"  | con tabulador y salto de línea |

  # ID: TC-API-RF01-02-006
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF01-02-006 @CA-10 @edge-case @api @regresion @riesgo-alto
  Esquema del escenario: Rechazar con 401 una contraseña fuera de los límites del registro: <caso>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/auth/login con email "ana@example.com" y password <password>
    # Resultado esperado
    Entonces la respuesta es 401 y el cuerpo es {"detail": "Credenciales incorrectas"}

    # Datos de entrada
    Ejemplos:
      | password      | caso          |
      | "a"           | 1 carácter    |
      | "abcdefg"     | 7 caracteres  |
      | 8 espacios    | solo espacios |
      | 73 letras "a" | 73 bytes      |
      | 10000 "a"     | muy larga     |

  # ID: TC-API-RF01-02-007
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF01-02-007 @CA-11 @edge-case @api @regresion @riesgo-alto
  Escenario: No truncar a 72 bytes la contraseña del login
    # Precondiciones
    Dado que existe el usuario con email "larga@example.com" y una password de 72 letras "a"
    # Pasos
    Cuando se envía POST /api/auth/login con 73 letras "a"
      # Datos de entrada: "larga@example.com" y 73 letras "a"
    # Resultado esperado
    Entonces la respuesta es 401
    Y con las 72 letras exactas la respuesta es 200

  # ID: TC-API-RF01-02-008
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF01-02-008 @CA-17 @negativo @api @regresion @riesgo-bajo
  Esquema del escenario: Rechazar en el login un email con caracteres no ASCII: <caso>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/auth/login con email "<email>" y password "Clave123"
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" indica el campo "email"

    # Datos de entrada
    Ejemplos:
      | email             | caso        |
      | ñandú@example.com | parte local |
      | ana@dominió.com   | dominio     |

  # ID: TC-API-RF01-02-009
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-API-RF01-02-009 @CA-01 @happy-path @api @regresion @riesgo-medio
  Escenario: Permitir el acceso tras varios intentos fallidos
    # Precondiciones
    Dado que se hicieron 10 intentos fallidos seguidos para "ana@example.com"
    # Pasos
    Cuando se envía POST /api/auth/login con las credenciales correctas
      # Datos de entrada: "ana@example.com" y "Clave123"
    # Resultado esperado
    Entonces los 10 intentos respondieron 401 y este responde 200

  # ID: TC-API-RF01-02-010
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF01-02-010 @CA-03 @negativo @api @regresion @riesgo-medio
  Escenario: Conservar los espacios de los extremos de la contraseña
    # Precondiciones
    Dado que existe el usuario con email "espacios@example.com" y password "  Clave123  "
    # Pasos
    Cuando se envía POST /api/auth/login con password "Clave123"
      # Datos de entrada: "espacios@example.com" y "Clave123"
    # Resultado esperado
    Entonces la respuesta es 401
    Y con "  Clave123  " la respuesta es 200

  # ID: TC-API-RF01-02-011
  # Tipo: Negativo
  # Técnica: Predicción de errores
  # Definición del usuario: la contraseña nunca aparece en una respuesta 422.
  @TC-API-RF01-02-011 @CA-04 @negativo @api @regresion @riesgo-alto
  Esquema del escenario: No repetir la contraseña en la respuesta 422 del login: <caso>
    # Precondiciones: las de los antecedentes
    # Pasos
    Cuando se envía POST /api/auth/login con password "Secreta-9x7Q" y <alteracion>
    # Resultado esperado
    Entonces la respuesta es 422 y el cuerpo no contiene "Secreta-9x7Q"

    # Datos de entrada
    Ejemplos:
      | alteracion            | caso           |
      | sin el campo "email"  | campo ausente  |
      | email "ana@"          | email inválido |

  # ID: TC-API-RF01-02-012
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-API-RF01-02-012 @CA-19 @negativo @api @regresion @riesgo-alto
  Esquema del escenario: Impedir el inicio de sesión de un usuario inactivo: <caso>
    # Precondiciones: las de los antecedentes
    Dado que POST /api/auth/login con las credenciales correctas responde 200
    Y "ana_01" pasa a tener is_active en false (cambiado en la base de datos)
    # Pasos
    Cuando se envía POST /api/auth/login con email "<email>" y password "<password>"
    # Resultado esperado
    Entonces la respuesta es 401 y el cuerpo es {"detail": "Credenciales incorrectas"}

    # Datos de entrada
    Ejemplos:
      | email           | password   | caso                          |
      | ana@example.com | Clave123   | credenciales correctas        |
      | ANA@Example.com | Clave123   | email en mayúsculas           |
      | ana@example.com | Incorrecta | contraseña errónea            |
