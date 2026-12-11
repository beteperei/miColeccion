# language: es
# En las tablas de datos, las comillas dobles delimitan el valor y no se escriben: conservan los espacios; "" es un campo vacío.
@RF01 @HU-RF01-01
Característica: Registrar una cuenta de coleccionista

  Antecedentes:
    Dado que los datos se reiniciaron con POST /api/test/reset

  # ID: TC-RF01-01-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF01-01-001 @CA-01 @CA-10 @happy-path @ui @smoke @riesgo-alto
  Escenario: Registrar una cuenta con datos que cumplen todas las reglas
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | ana_01          |
      | auth-email-input    | ana@example.com |
      | auth-password-input | Clave123        |
    # Resultado esperado
    Entonces se muestra la ruta "/dashboard"
    Y localStorage tiene un valor en la clave "access_token"
    Y se muestra el elemento "btn-logout"

  # ID: TC-RF01-01-002
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF01-01-002 @CA-02 @happy-path @ui @regresion @riesgo-alto
  Escenario: Verificar el contenido y la vigencia del token guardado al registrarse
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | ana_01          |
      | auth-email-input    | ana@example.com |
      | auth-password-input | Clave123        |
    # Resultado esperado
    Entonces el valor de "access_token" en localStorage es un JWT con algoritmo "HS256" y firma verificable con JWT_SECRET
    Y su payload tiene "username" igual a "ana_01" y "user_id" numérico igual al id del usuario creado
    Y su "exp" está 24 horas después del momento del envío, con una tolerancia de 60 segundos

  # ID: TC-RF01-01-003
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF01-01-003 @CA-04 @edge-case @ui @regresion @riesgo-medio
  Esquema del escenario: Aceptar un username en los límites y clases válidas: <caso>
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | <username>      |
      | auth-email-input    | ana@example.com |
      | auth-password-input | Clave123        |
    # Resultado esperado
    Entonces se muestra la ruta "/dashboard"
    Y el payload de "access_token" tiene "username" igual a "<username>"

    # Datos de entrada
    Ejemplos:
      | username                       | caso                      |
      | abc                            | 3 caracteres              |
      | abcd                           | 4 caracteres              |
      | abcdefghijklmnopqrstuvwxyz123  | 29 caracteres             |
      | abcdefghijklmnopqrstuvwxyz1234 | 30 caracteres             |
      | a_1                            | una sola letra            |
      | _a_                            | letra entre guiones bajos |

  # ID: TC-RF01-01-004
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF01-01-004 @CA-04 @CA-13 @CA-19 @edge-case @ui @regresion @riesgo-medio
  Esquema del escenario: Rechazar un username fuera de los límites de longitud: <caso>
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | <username>      |
      | auth-email-input    | ana@example.com |
      | auth-password-input | Clave123        |
    # Resultado esperado
    Entonces "auth-error-msg" muestra el texto "Revisa el campo nombre de usuario"
    Y se muestra la ruta "/register"
    Y localStorage no tiene la clave "access_token"

    # Datos de entrada
    Ejemplos:
      | username                        | caso                              |
      | ab                              | 2 caracteres                      |
      | abcdefghijklmnopqrstuvwxyz12345 | 31 caracteres                     |
      | "  ab  "                        | 2 caracteres tras quitar espacios |

  # ID: TC-RF01-01-005
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF01-01-005 @CA-04 @negativo @ui @regresion @riesgo-medio
  Esquema del escenario: Rechazar un username con contenido no permitido: <caso>
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | <username>      |
      | auth-email-input    | ana@example.com |
      | auth-password-input | Clave123        |
    # Resultado esperado
    Entonces "auth-error-msg" muestra el texto "Revisa el campo nombre de usuario"
    Y se muestra la ruta "/register"
    Y localStorage no tiene la clave "access_token"

    # Datos de entrada
    Ejemplos:
      | username  | caso               |
      | 123       | solo dígitos       |
      | ___       | solo guiones bajos |
      | 12_34     | sin ninguna letra  |
      | ana perez | espacio interno    |
      | ana-perez | guion medio        |
      | ana.perez | punto              |
      | peña      | letra ñ            |
      | josé      | vocal con tilde    |
      | "     "   | solo espacios      |

  # ID: TC-RF01-01-006
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF01-01-006 @CA-04 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Rechazar un username con contenido malicioso o emojis: <caso>
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | <username>      |
      | auth-email-input    | ana@example.com |
      | auth-password-input | Clave123        |
    # Resultado esperado
    Entonces "auth-error-msg" muestra el texto "Revisa el campo nombre de usuario"
    Y se muestra la ruta "/register"
    Y no se ejecuta ningún diálogo ni script en la página

    # Datos de entrada
    Ejemplos:
      | username                  | caso          |
      | <script>alert(1)</script> | XSS           |
      | ana' OR '1'='1            | inyección SQL |
      | ana😀                      | emoji         |

  # ID: TC-RF01-01-007
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF01-01-007 @CA-12 @happy-path @ui @regresion @riesgo-alto
  Escenario: Guardar el username sin espacios en los extremos y en minúsculas
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | "  AnA  "       |
      | auth-email-input    | ana@example.com |
      | auth-password-input | Clave123        |
    # Resultado esperado
    Entonces se muestra la ruta "/dashboard"
    Y el payload de "access_token" tiene "username" igual a "ana"

  # ID: TC-RF01-01-008
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF01-01-008 @CA-05 @edge-case @ui @regresion @riesgo-alto
  Esquema del escenario: Aceptar una contraseña en los límites válidos: <caso>
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | ana_01          |
      | auth-email-input    | ana@example.com |
      | auth-password-input | "<password>"    |
    # Resultado esperado
    Entonces se muestra la ruta "/dashboard"

    # Datos de entrada
    Ejemplos:
      | password                                                                 | caso                      |
      | abcdefgh                                                                 | 8 caracteres              |
      | abcdefghi                                                                | 9 caracteres              |
      | ab cd ef                                                                 | 8 caracteres con espacios |
      | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa  | 71 bytes                  |
      | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa | 72 bytes                  |
      | ññññññññññññññññññññññññññññññññññññ                                     | 36 letras ñ, 72 bytes     |
      | Clave😀12                                                                 | con emoji                 |

  # ID: TC-RF01-01-009
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF01-01-009 @CA-05 @CA-16 @CA-19 @edge-case @ui @regresion @riesgo-alto
  Esquema del escenario: Rechazar una contraseña fuera de los límites: <caso>
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | ana_01          |
      | auth-email-input    | ana@example.com |
      | auth-password-input | <password>      |
    # Resultado esperado
    Entonces "auth-error-msg" muestra el texto "Revisa el campo contraseña"
    Y se muestra la ruta "/register"
    Y localStorage no tiene la clave "access_token"

    # Datos de entrada
    Ejemplos:
      | password                                                                  | caso                  |
      | abcdefg                                                                   | 7 caracteres          |
      | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa | 73 bytes              |
      | ñññññññññññññññññññññññññññññññññññññ                                     | 37 letras ñ, 74 bytes |

  # ID: TC-RF01-01-010
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF01-01-010 @CA-16 @negativo @ui @regresion @riesgo-medio
  Escenario: Enviar al backend los datos inválidos sin validación previa del navegador
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | ana_01   |
      | auth-email-input    | ana      |
      | auth-password-input | Clave123 |
    # Resultado esperado
    Entonces el navegador envía POST /api/auth/register y recibe el código 422
    Y "auth-error-msg" muestra el texto "Revisa el campo email"

  # ID: TC-RF01-01-011
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF01-01-011 @CA-06 @CA-19 @negativo @ui @regresion @riesgo-medio
  Esquema del escenario: Rechazar un email con formato inválido: <caso>
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | ana_01   |
      | auth-email-input    | <email>  |
      | auth-password-input | Clave123 |
    # Resultado esperado
    Entonces "auth-error-msg" muestra el texto "Revisa el campo email"
    Y se muestra la ruta "/register"
    Y localStorage no tiene la clave "access_token"

    # Datos de entrada
    Ejemplos:
      | email            | caso                          |
      | ana              | sin arroba                    |
      | ana@             | sin dominio                   |
      | @example.com     | sin parte local               |
      | ana example.com  | espacio en lugar de arroba    |
      | ana@example      | sin dominio de nivel superior |
      | ana@@example.com | dos arrobas                   |
      | ' OR '1'='1      | inyección SQL                 |

  # ID: TC-RF01-01-012
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF01-01-012 @CA-15 @edge-case @ui @regresion @riesgo-medio
  Esquema del escenario: Aceptar un email en la longitud máxima: <longitud> caracteres
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | ana_01   |
      | auth-email-input    | <email>  |
      | auth-password-input | Clave123 |
    # Resultado esperado
    Entonces se muestra la ruta "/dashboard"

    # Datos de entrada
    Ejemplos:
      | email                                                                                                                                                                                                                                                          | longitud |
      | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa@bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb.ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc.dddddddddddddddddddddddddddddddddddddddddddddddddddddddd.com  | 253      |
      | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa@bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb.ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc.ddddddddddddddddddddddddddddddddddddddddddddddddddddddddd.com | 254      |

  # ID: TC-RF01-01-013
  # Tipo: Límite
  # Técnica: BVA
  @TC-RF01-01-013 @CA-15 @edge-case @ui @regresion @riesgo-medio
  Escenario: Rechazar un email de 255 caracteres
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | ana_01                                                                                                                                                                                                                                                          |
      | auth-email-input    | aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa@bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb.ccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc.dddddddddddddddddddddddddddddddddddddddddddddddddddddddddd.com |
      | auth-password-input | Clave123                                                                                                                                                                                                                                                        |
    # Resultado esperado
    Entonces "auth-error-msg" muestra el texto "Revisa el campo email"
    Y se muestra la ruta "/register"
    Y localStorage no tiene la clave "access_token"

  # ID: TC-RF01-01-014
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-RF01-01-014 @CA-07 @CA-19 @negativo @ui @regresion @riesgo-medio
  Esquema del escenario: Indicar el primer campo inválido según el orden del formulario: <caso>
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | <username> |
      | auth-email-input    | <email>    |
      | auth-password-input | <password> |
    # Resultado esperado
    Entonces "auth-error-msg" muestra el texto "<mensaje>"
    Y se muestra la ruta "/register"
    Y localStorage no tiene la clave "access_token"

    # Datos de entrada
    Ejemplos:
      | username | email           | password | mensaje                           | caso                         |
      | ""       | ana@example.com | Clave123 | Revisa el campo nombre de usuario | solo username vacío          |
      | ana_01   | ""              | Clave123 | Revisa el campo email             | solo email vacío             |
      | ana_01   | ana@example.com | ""       | Revisa el campo contraseña        | solo contraseña vacía        |
      | ""       | ""              | Clave123 | Revisa el campo nombre de usuario | username y email vacíos      |
      | ""       | ana@example.com | ""       | Revisa el campo nombre de usuario | username y contraseña vacíos |
      | ana_01   | ana@            | abc      | Revisa el campo email             | email y contraseña inválidos |
      | ""       | ""              | ""       | Revisa el campo nombre de usuario | los tres vacíos              |

  # ID: TC-RF01-01-015
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-RF01-01-015 @CA-08 @CA-11 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Rechazar el registro con datos ya usados: <caso>
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | <username> |
      | auth-email-input    | <email>    |
      | auth-password-input | Clave123   |
    # Resultado esperado
    Entonces "auth-error-msg" muestra el texto "<mensaje>"
    Y se muestra la ruta "/register"
    Y localStorage no tiene la clave "access_token"

    # Datos de entrada
    Ejemplos:
      | username     | email                 | mensaje                                 | caso                            |
      | ana_01       | otra@example.com      | El nombre de usuario ya está registrado | username repetido               |
      | ANA_01       | otra@example.com      | El nombre de usuario ya está registrado | username repetido en mayúsculas |
      | "  ana_01  " | otra@example.com      | El nombre de usuario ya está registrado | username repetido con espacios  |
      | otra_01      | ana@example.com       | El email ya está registrado             | email repetido                  |
      | otra_01      | ANA@Example.com       | El email ya está registrado             | email repetido en mayúsculas    |
      | otra_01      | "  ana@example.com  " | El email ya está registrado             | email repetido con espacios     |
      | ana_01       | ana@example.com       | El nombre de usuario ya está registrado | ambos repetidos                 |

  # ID: TC-RF01-01-016
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF01-01-016 @CA-14 @happy-path @ui @regresion @riesgo-alto
  Escenario: Iniciar sesión en minúsculas con una cuenta registrada con mayúsculas en el email
    # Precondiciones
    Dado que existe el usuario "ana_01" registrado con email "Ana@Example.COM" y contraseña "Clave123"
    Y el visitante sin sesión está en "/login"
    # Pasos
    Cuando envía el formulario de inicio de sesión con los datos:
      # Datos de entrada
      | auth-email-input    | ana@example.com |
      | auth-password-input | Clave123        |
    # Resultado esperado
    Entonces se muestra la ruta "/dashboard"

  # ID: TC-RF01-01-017
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF01-01-017 @CA-18 @happy-path @ui @regresion @riesgo-medio
  Escenario: Registrar un email con espacios en los extremos
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | ana_01                |
      | auth-email-input    | "  ana@example.com  " |
      | auth-password-input | Clave123              |
    # Resultado esperado
    Entonces se muestra la ruta "/dashboard"

  # ID: TC-RF01-01-018
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RF01-01-018 @CA-17 @happy-path @ui @regresion @riesgo-bajo
  Escenario: Navegar del registro al inicio de sesión
    # Precondiciones
    Dado que el visitante sin sesión está en "/register"
    # Pasos
    Cuando pulsa el enlace a inicio de sesión
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces se muestra la ruta "/login"

  # ID: TC-RF01-01-019
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF01-01-019 @CA-20 @negativo @ui @regresion @riesgo-medio
  Escenario: Enviar una sola solicitud al pulsar dos veces el botón de registro
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    Y la respuesta de la API demora 2 segundos
    Y el formulario tiene username "ana_01", email "ana@example.com" y contraseña "Clave123"
    # Pasos
    Cuando hace doble clic en "auth-submit-btn"
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces "auth-submit-btn" está deshabilitado mientras se espera la respuesta
    Y el navegador envía una sola solicitud a la API
    Y no se muestra el elemento "auth-error-msg"
    Y se muestra la ruta "/dashboard"

  # ID: TC-RF01-01-020
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-RF01-01-020 @CA-21 @negativo @ui @regresion @riesgo-medio
  Esquema del escenario: Informar un fallo al registrarse: <caso>
    # Precondiciones
    Dado que el visitante sin sesión está en "/register"
    Y la solicitud a la API <fallo>
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | ana_01          |
      | auth-email-input    | ana@example.com |
      | auth-password-input | Clave123        |
    # Resultado esperado
    Entonces "auth-error-msg" muestra el texto "No se pudo completar la solicitud. Inténtalo de nuevo"
    Y se muestra la ruta "/register"
    Y los campos del formulario conservan los datos enviados
    Y "auth-submit-btn" está habilitado
    Y localStorage no tiene la clave "access_token"

    # Datos de entrada
    Ejemplos:
      | fallo                       | caso               |
      | responde con el código 500  | error del servidor |
      | falla por falta de conexión | sin conexión       |

  # ID: TC-RF01-01-021
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF01-01-021 @CA-22 @negativo @ui @regresion @riesgo-bajo
  Esquema del escenario: Rechazar un email con caracteres no ASCII: <caso>
    # Precondiciones
    Dado que no existe ningún usuario registrado
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con los datos:
      # Datos de entrada
      | auth-username-input | ana_01   |
      | auth-email-input    | <email>  |
      | auth-password-input | Clave123 |
    # Resultado esperado
    Entonces "auth-error-msg" muestra el texto "Revisa el campo email"
    Y se muestra la ruta "/register"
    Y localStorage no tiene la clave "access_token"

    # Datos de entrada
    Ejemplos:
      | email             | caso        |
      | ñandú@example.com | parte local |
      | ana@dominió.com   | dominio     |

  # ID: TC-RF01-01-022
  # Tipo: Positivo
  # Técnica: EP
  @TC-RF01-01-022 @CA-23 @happy-path @ui @regresion @riesgo-medio
  Esquema del escenario: Mostrar el registro en <caso> sin desbordamiento horizontal
    # Precondiciones
    Dado que el visitante no tiene sesión
    Y la ventana de Chromium mide <ancho> x <alto> píxeles
    # Pasos
    Cuando entra a "/register"
    # Resultado esperado
    Entonces el ancho desplazable del documento no supera el ancho visible

    # Datos de entrada
    Ejemplos:
      | ancho | alto | caso    |
      | 1920  | 1080 | desktop |
      | 375   | 812  | móvil   |

  # ID: TC-RF01-01-023
  # Tipo: Negativo
  # Técnica: EP
  @TC-RF01-01-023 @CA-24 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Rechazar el registro con datos de un usuario inactivo: <caso>
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com" y contraseña "Clave123"
    Y "ana_01" se desactivó en la base de datos (is_active = false)
    Y el visitante sin sesión está en "/register"
    # Pasos
    Cuando envía el formulario de registro con username "<username>", email "<email>" y contraseña "Clave123"
    # Resultado esperado
    Entonces "auth-error-msg" muestra "<mensaje>"
    Y se mantiene la ruta "/register"

    # Datos de entrada
    Ejemplos:
      | username | email            | mensaje                                 | caso     |
      | ana_01   | otra@example.com | El nombre de usuario ya está registrado | username |
      | otra_01  | ana@example.com  | El email ya está registrado             | email    |
