# language: es
# En las tablas, las comillas dobles delimitan el valor y no se escriben: conservan los espacios; "" es un campo vacío.
# "registro válido" = POST /api/auth/register con username "ana_01", email "ana@example.com" y password "Clave123".
@RF01 @HU-RF01-01
Característica: Registrar una cuenta de coleccionista por API

  Antecedentes:
    Dado que la base de datos no tiene ningún usuario

  # ID: TC-API-RF01-01-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF01-01-001 @CA-01 @happy-path @api @smoke @riesgo-alto
  Escenario: Registrar una cuenta y obtener 201 sin datos confidenciales
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía POST /api/auth/register con:
      # Datos de entrada
      | username | ana_01          |
      | email    | ana@example.com |
      | password | Clave123        |
    # Resultado esperado
    Entonces la respuesta es 201
    Y el cuerpo tiene solo "id" entero, "username" "ana_01", "email" "ana@example.com", "access_token" y "token_type" "bearer"
    Y el cuerpo no contiene la contraseña ni su hash
    Y la base de datos tiene un solo usuario, con ese id, username y email

  # ID: TC-API-RF01-01-002
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF01-01-002 @CA-02 @happy-path @api @regresion @riesgo-alto
  Escenario: Verificar la firma, el contenido y la vigencia del token del registro
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido
      # Datos de entrada: los del registro válido
    # Resultado esperado
    Entonces "access_token" es un JWT con algoritmo "HS256" y firma verificable con JWT_SECRET
    Y su payload tiene "user_id" entero igual al "id" de la respuesta y "username" "ana_01"
    Y su "exp" está 24 horas después del envío, con tolerancia de 60 segundos

  # ID: TC-API-RF01-01-003
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF01-01-003 @CA-03 @happy-path @api @regresion @riesgo-alto
  Escenario: Almacenar la contraseña con un hash seguro y con sal
    # Precondiciones: Ninguna
    # Pasos
    Cuando se registran dos usuarios con la misma contraseña
      # Datos de entrada
      | username | email           | password |
      | ana_01   | ana@example.com | Clave123 |
      | beto_01  | beto@example.com| Clave123 |
    # Resultado esperado
    Entonces cada valor guardado tiene el formato de bcrypt, argon2, scrypt o PBKDF2
    Y ningún valor guardado contiene "Clave123"
    Y los dos valores guardados son distintos

  # ID: TC-API-RF01-01-004
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF01-01-004 @CA-04 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: Aceptar un username en los límites y clases válidas: <caso>
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido con username "<username>"
    # Resultado esperado
    Entonces la respuesta es 201 y "username" es "<username>"

    # Datos de entrada
    Ejemplos:
      | username                       | caso                      |
      | abc                            | 3 caracteres              |
      | abcd                           | 4 caracteres              |
      | abcdefghijklmnopqrstuvwxyz123  | 29 caracteres             |
      | abcdefghijklmnopqrstuvwxyz1234 | 30 caracteres             |
      | ana_01                         | con guion bajo y dígitos  |
      | a_1                            | una sola letra            |
      | _a_                            | letra entre guiones bajos |

  # ID: TC-API-RF01-01-005
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF01-01-005 @CA-04 @CA-13 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar un username fuera de los límites de longitud: <caso>
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido con username "<username>"
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" es una lista que indica el campo "username"
    Y no se crea ningún usuario

    # Datos de entrada
    Ejemplos:
      | username                        | caso                              |
      | ab                              | 2 caracteres                      |
      | abcdefghijklmnopqrstuvwxyz12345 | 31 caracteres                     |
      | "  ab  "                        | 2 caracteres tras quitar espacios |

  # ID: TC-API-RF01-01-006
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF01-01-006 @CA-04 @negativo @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar un username con contenido no permitido: <caso>
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido con username "<username>"
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" es una lista que indica el campo "username"
    Y no se crea ningún usuario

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

  # ID: TC-API-RF01-01-007
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF01-01-007 @CA-04 @negativo @api @regresion @riesgo-alto
  Esquema del escenario: Rechazar un username con contenido malicioso o emojis: <caso>
    # Precondiciones
    Dado que existe un usuario "previo_01"
    # Pasos
    Cuando se envía un registro con username "<username>" y email no registrado
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" indica el campo "username"
    Y la tabla de usuarios no cambia

    # Datos de entrada
    Ejemplos:
      | username                  | caso          |
      | <script>alert(1)</script> | XSS           |
      | ana' OR '1'='1            | inyección SQL |
      | a'; DROP TABLE users; --  | borrado SQL   |
      | ana😀                      | emoji         |

  # ID: TC-API-RF01-01-008
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF01-01-008 @CA-05 @edge-case @api @regresion @riesgo-alto
  Esquema del escenario: Aceptar una contraseña en los límites válidos e iniciar sesión con ella: <caso>
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido con password "<password>" y luego POST /api/auth/login con la misma
    # Resultado esperado
    Entonces el registro responde 201 y el login responde 200

    # Datos de entrada
    Ejemplos:
      | password     | caso                        |
      | 8 letras "a" | 8 caracteres                |
      | 9 letras "a" | 9 caracteres                |
      | "ab cd ef"   | 8 caracteres con espacios   |
      | 8 espacios   | solo espacios               |
      | 8 letras "ñ" | 8 caracteres, 16 bytes      |
      | 8 emojis     | 8 caracteres, 32 bytes      |
      | 71 letras "a"| 71 bytes                    |
      | 72 letras "a"| 72 bytes                    |
      | 36 letras "ñ"| 72 bytes en 36 caracteres   |

  # ID: TC-API-RF01-01-009
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF01-01-009 @CA-05 @edge-case @api @regresion @riesgo-alto
  Esquema del escenario: Rechazar una contraseña fuera de los límites: <caso>
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido con password "<password>"
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" indica el campo "password"
    Y no se crea ningún usuario

    # Datos de entrada
    Ejemplos:
      | password      | caso                      |
      | 7 letras "a"  | 7 caracteres              |
      | 7 letras "ñ"  | 7 caracteres, 14 bytes    |
      | 4 emojis      | 4 caracteres, 16 bytes    |
      | 73 letras "a" | 73 bytes                  |
      | 37 letras "ñ" | 74 bytes en 37 caracteres |

  # ID: TC-API-RF01-01-010
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF01-01-010 @CA-06 @negativo @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar un email con formato inválido: <caso>
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido con email "<email>"
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" indica el campo "email"
    Y no se crea ningún usuario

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

  # ID: TC-API-RF01-01-011
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF01-01-011 @CA-07 @negativo @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar un campo obligatorio <condicion>: <campo>
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido con el campo "<campo>" <condicion>
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" es una lista que indica el campo "<campo>"
    Y no se crea ningún usuario

    # Datos de entrada
    Ejemplos:
      | campo    | condicion |
      | username | ausente   |
      | email    | ausente   |
      | password | ausente   |
      | username | vacío     |
      | email    | vacío     |
      | password | vacío     |

  # ID: TC-API-RF01-01-012
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF01-01-012 @CA-07 @negativo @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar un campo con valor nulo o de otro tipo: <campo> = <valor>
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido con el campo "<campo>" igual a <valor>
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" indica el campo "<campo>"
    Y no se crea ningún usuario

    # Datos de entrada
    Ejemplos:
      | campo    | valor            |
      | username | null             |
      | username | 12345            |
      | email    | null             |
      | email    | ["a@example.com"]|
      | password | null             |
      | password | 12345678         |

  # ID: TC-API-RF01-01-013
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF01-01-013 @CA-07 @negativo @api @regresion @riesgo-bajo
  Esquema del escenario: Rechazar un cuerpo que no es un objeto JSON válido: <caso>
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía POST /api/auth/register con <cuerpo>
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" es una lista
    Y no se crea ningún usuario

    # Datos de entrada
    Ejemplos:
      | caso              | cuerpo                                       |
      | sin cuerpo        | cuerpo vacío                                 |
      | JSON mal formado  | el texto {"username":                        |
      | lista             | el texto []                                  |
      | formulario        | los datos del registro válido como formulario|

  # ID: TC-API-RF01-01-014
  # Tipo: Negativo
  # Técnica: Tabla de Decisión
  @TC-API-RF01-01-014 @CA-08 @negativo @api @regresion @riesgo-alto
  Esquema del escenario: Rechazar el registro con datos ya usados: <caso>
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com"
    # Pasos
    Cuando se envía un registro con username "<username>" y email "<email>"
    # Resultado esperado
    Entonces la respuesta es 400 y el cuerpo es {"detail": "<mensaje>"}
    Y la tabla de usuarios no cambia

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

  # ID: TC-API-RF01-01-015
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF01-01-015 @CA-09 @negativo @api @regresion @riesgo-alto
  Escenario: Crear una sola cuenta con registros simultáneos del mismo username
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envían al mismo tiempo dos registros con el mismo username y emails distintos, 5 veces con un username nuevo cada vez
      # Datos de entrada: username "ana_0N", emails "a_N@example.com" y "b_N@example.com", password "Clave123"
    # Resultado esperado
    Entonces en cada ronda una respuesta es 201 y la otra 400 {"detail": "El nombre de usuario ya está registrado"}
    Y la base de datos tiene un solo usuario por username

  # ID: TC-API-RF01-01-016
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-API-RF01-01-016 @CA-09 @negativo @api @regresion @riesgo-alto
  Escenario: Crear una sola cuenta con registros simultáneos del mismo email
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envían al mismo tiempo dos registros con el mismo email y usernames distintos, 5 veces con un email nuevo cada vez
      # Datos de entrada: usernames "a_N" y "b_N", email "ana_N@example.com", password "Clave123"
    # Resultado esperado
    Entonces en cada ronda una respuesta es 201 y la otra 400 {"detail": "El email ya está registrado"}
    Y la base de datos tiene un solo usuario por email

  # ID: TC-API-RF01-01-017
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF01-01-017 @CA-12 @happy-path @api @regresion @riesgo-alto
  Escenario: Guardar el username sin espacios en los extremos y en minúsculas
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido con username "  AnA  "
      # Datos de entrada: username "  AnA  "
    # Resultado esperado
    Entonces la respuesta es 201
    Y el "username" de la respuesta, del token y de la base de datos es "ana"

  # ID: TC-API-RF01-01-018
  # Tipo: Positivo
  # Técnica: EP
  @TC-API-RF01-01-018 @CA-14 @CA-18 @happy-path @api @regresion @riesgo-alto
  Esquema del escenario: Normalizar el email: <caso>
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido con email "<email>"
    # Resultado esperado
    Entonces la respuesta es 201
    Y el "email" de la respuesta y de la base de datos es "ana@example.com"

    # Datos de entrada
    Ejemplos:
      | email                 | caso                         |
      | Ana@Example.COM       | con mayúsculas               |
      | "  ana@example.com  " | con espacios en los extremos |

  # ID: TC-API-RF01-01-019
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF01-01-019 @CA-15 @edge-case @api @regresion @riesgo-medio
  Esquema del escenario: Aceptar un email de <longitud> caracteres
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido con un email de formato válido de <longitud> caracteres
    # Resultado esperado
    Entonces la respuesta es 201 y "email" es el enviado

    # Datos de entrada
    Ejemplos:
      | longitud |
      | 253      |
      | 254      |

  # ID: TC-API-RF01-01-020
  # Tipo: Límite
  # Técnica: BVA
  @TC-API-RF01-01-020 @CA-15 @edge-case @api @regresion @riesgo-medio
  Escenario: Rechazar un email de 255 caracteres
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido con un email de formato válido de 255 caracteres
      # Datos de entrada: email de 255 caracteres
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" indica el campo "email"
    Y no se crea ningún usuario

  # ID: TC-API-RF01-01-021
  # Tipo: Negativo
  # Técnica: EP
  @TC-API-RF01-01-021 @CA-22 @negativo @api @regresion @riesgo-medio
  Esquema del escenario: Rechazar un email con caracteres no ASCII: <caso>
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido con email "<email>"
    # Resultado esperado
    Entonces la respuesta es 422 y "detail" indica el campo "email"
    Y no se crea ningún usuario

    # Datos de entrada
    Ejemplos:
      | email                 | caso                                   |
      | ñandú@example.com     | parte local                            |
      | ana@dominió.com       | dominio                                |
      | Kate@example.com      | signo Kelvin U+212A en lugar de la "K" |

  # ID: TC-API-RF01-01-022
  # Tipo: Negativo
  # Técnica: Predicción de errores
  # Definición del usuario: un campo no especificado se ignora.
  @TC-API-RF01-01-022 @CA-01 @negativo @api @regresion @riesgo-medio
  Escenario: Ignorar un campo no especificado en el registro
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido con el campo adicional "id" 999
      # Datos de entrada: los del registro válido más "id" 999
    # Resultado esperado
    Entonces la respuesta es 201 y el "id" es el asignado por el servidor, distinto de 999
    Y la base de datos tiene un solo usuario con ese "id"

  # ID: TC-API-RF01-01-023
  # Tipo: Negativo
  # Técnica: Predicción de errores
  # Definición del usuario: la contraseña nunca aparece en una respuesta 422.
  @TC-API-RF01-01-023 @CA-05 @CA-07 @negativo @api @regresion @riesgo-alto
  Esquema del escenario: No repetir la contraseña en la respuesta 422 del registro: <caso>
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido con password "<password>" y <alteracion>
    # Resultado esperado
    Entonces la respuesta es 422 y el cuerpo no contiene "<password>"

    # Datos de entrada
    Ejemplos:
      | password     | alteracion                    | caso                |
      | Zq9!x7       | ningún otro cambio            | contraseña corta    |
      | Secreta-9x7Q | sin el campo "email"          | campo ausente       |
      | Secreta-9x7Q | email "ana@"                  | email inválido      |
      | Secreta-9x7Q | el cuerpo enviado como lista  | cuerpo no es objeto |

  # ID: TC-API-RF01-01-024
  # Tipo: Límite
  # Técnica: Predicción de errores
  # Definición del usuario: tabuladores y saltos de línea en los extremos se recortan como los espacios.
  @TC-API-RF01-01-024 @CA-12 @CA-18 @edge-case @api @regresion @riesgo-bajo
  Escenario: Recortar tabuladores y saltos de línea de username y email
    # Precondiciones: Ninguna
    # Pasos
    Cuando se envía un registro válido con username y email rodeados de tabuladores y saltos de línea
      # Datos de entrada: "\tana_01\n" y "\r\n\tana@example.com\t\n"
    # Resultado esperado
    Entonces la respuesta es 201
    Y "username" es "ana_01" y "email" es "ana@example.com" en la respuesta y en la base de datos

  # ID: TC-API-RF01-01-025
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-API-RF01-01-025 @CA-24 @negativo @api @regresion @riesgo-alto
  Esquema del escenario: Rechazar el registro con datos de un usuario inactivo: <caso>
    # Precondiciones
    Dado que existe el usuario "ana_01" con email "ana@example.com"
    Y ese usuario tiene is_active en false (cambiado en la base de datos)
    # Pasos
    Cuando se envía un registro con username "<username>" y email "<email>"
    # Resultado esperado
    Entonces la respuesta es 400 y el cuerpo es {"detail": "<mensaje>"}
    Y la tabla de usuarios no cambia y "ana_01" sigue inactivo

    # Datos de entrada
    Ejemplos:
      | username | email            | mensaje                                 | caso                            |
      | ana_01   | otra@example.com | El nombre de usuario ya está registrado | username reservado              |
      | ANA_01   | otra@example.com | El nombre de usuario ya está registrado | username reservado en mayúsculas |
      | otra_01  | ana@example.com  | El email ya está registrado             | email reservado                 |
      | otra_01  | ANA@Example.com  | El email ya está registrado             | email reservado en mayúsculas   |
