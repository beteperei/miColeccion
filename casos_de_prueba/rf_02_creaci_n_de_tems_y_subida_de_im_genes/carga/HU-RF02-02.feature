# language: es
# Umbrales aprobados por el usuario; no figuran en RF-02 ni en RNF-01.
@RF02 @HU-RF02-02
Característica: Carga de POST /api/items

  # ID: TC-LOAD-RF02-02-001
  # Tipo: Carga
  # Técnica: Rendimiento
  @TC-LOAD-RF02-02-001 @CA-01 @carga @smoke @riesgo-medio
  Escenario: Verificar el script y los datos del registro con fotografía con 1 usuario virtual
    # Precondiciones
    Dado que existen 50 usuarios creados por API antes de medir
    # Pasos
    Cuando 1 usuario virtual envía POST /api/items durante 30 s con 1 s de pausa
      # Datos de entrada: token del usuario de cada usuario virtual, datos base y un PNG de 50 KB en "image"; las iteraciones alternan con y sin fotografía
    # Resultado esperado
    Entonces cada respuesta es 201 con el "name" enviado y una "image_url" propia en /static/
    Y el percentil 95 es menor a 1000 ms
    Y los errores son menos del 1 %

  # ID: TC-LOAD-RF02-02-002
  # Tipo: Carga
  # Técnica: Rendimiento
  @TC-LOAD-RF02-02-002 @CA-01 @carga @regresion @riesgo-alto
  Escenario: Medir el registro con fotografía con 50 usuarios virtuales concurrentes
    # Precondiciones
    Dado que existen 50 usuarios creados por API antes de medir
    Y la prueba de humo pasó
    # Pasos
    Cuando los usuarios virtuales envían POST /api/items con 1 s de pausa: subida de 30 s hasta 50, 2 minutos sostenidos y bajada de 10 s
      # Datos de entrada: token del usuario de cada usuario virtual, datos base y un PNG de 50 KB en "image"; las iteraciones alternan con y sin fotografía
    # Resultado esperado
    Entonces cada respuesta es 201 con el "name" enviado y una "image_url" propia en /static/
    Y el percentil 95 es menor a 1000 ms
    Y los errores son menos del 1 %
