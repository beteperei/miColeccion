# language: es
# Umbrales aprobados por el usuario; no figuran en los requerimientos.
@RF01 @HU-RF01-02
Característica: Carga de POST /api/auth/login

  # ID: TC-LOAD-RF01-02-001
  # Tipo: Carga
  # Técnica: Rendimiento
  @TC-LOAD-RF01-02-001 @CA-01 @carga @smoke @riesgo-medio
  Escenario: Verificar el script y los datos de el inicio de sesión con 1 usuario virtual
    # Precondiciones
    Dado que existen 50 usuarios creados por API antes de medir
    # Pasos
    Cuando 1 usuario virtual envía POST /api/auth/login durante 30 s con 1 s de pausa
      # Datos de entrada: email del usuario de cada usuario virtual y password "Clave123"
    # Resultado esperado
    Entonces cada respuesta es 200 con el username esperado y un access_token
    Y el percentil 95 es menor a 1000 ms
    Y los errores son menos del 1 %

  # ID: TC-LOAD-RF01-02-002
  # Tipo: Carga
  # Técnica: Rendimiento
  @TC-LOAD-RF01-02-002 @CA-01 @carga @regresion @riesgo-alto
  Escenario: Medir el inicio de sesión con 50 usuarios virtuales concurrentes
    # Precondiciones
    Dado que existen 50 usuarios creados por API antes de medir
    Y la prueba de humo pasó
    # Pasos
    Cuando los usuarios virtuales envían POST /api/auth/login con 1 s de pausa: subida de 30 s hasta 50, 2 minutos sostenidos y bajada de 10 s
      # Datos de entrada: email del usuario de cada usuario virtual y password "Clave123"
    # Resultado esperado
    Entonces cada respuesta es 200 con el username esperado y un access_token
    Y el percentil 95 es menor a 1000 ms
    Y los errores son menos del 1 %
