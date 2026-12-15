# language: es
# Script: edicion_eliminacion
# Umbrales propuestos por QA, pendientes de aprobación: ningún requerimiento define umbrales para PUT /api/items/{id}. Propuesta: p95 < 1000 ms, p99 < 2000 ms y errores < 1 %.
@RF04 @HU-RF04-01
Característica: Carga de PUT /api/items/{id}

  # ID: TC-LOAD-RF04-01-001
  # Tipo: Carga
  # Técnica: Rendimiento
  @TC-LOAD-RF04-01-001 @CA-01 @carga @smoke @riesgo-medio
  Escenario: Verificar el script y los datos de la edición de un ítem con 1 usuario virtual
    # Precondiciones
    Dado que existen 10 usuarios con sesión válida; en cada iteración el usuario virtual crea un ítem por API (POST /api/items, Figuras, cost_price 10.50, quantity 2, sin imagen) antes de medir
    # Pasos
    Cuando 1 usuario virtual envía PUT /api/items/{id} sobre el ítem recién creado durante 30 s con 1 s de pausa
      # Datos de entrada: token del usuario dueño; multipart con name "Goku SSJ", description "Edición 2", cost_price "60.50", quantity "3" e is_public "true"
    # Resultado esperado
    Entonces cada respuesta es 200 con id igual al del ítem, name "Goku SSJ", cost_price 60.5, quantity 3 e is_public true
    Y el percentil 95 es menor a 1000 ms
    Y el percentil 99 es menor a 2000 ms
    Y los errores son menos del 1 %

  # ID: TC-LOAD-RF04-01-002
  # Tipo: Carga
  # Técnica: Rendimiento
  @TC-LOAD-RF04-01-002 @CA-01 @carga @regresion @riesgo-alto
  Escenario: Medir la edición de un ítem con 50 usuarios virtuales concurrentes
    # Precondiciones
    Dado que existen 10 usuarios con sesión válida; en cada iteración el usuario virtual crea un ítem por API (POST /api/items, Figuras, cost_price 10.50, quantity 2, sin imagen) antes de medir
    Y la prueba de humo pasó
    # Pasos
    Cuando los usuarios virtuales envía PUT /api/items/{id} sobre el ítem recién creado con 1 s de pausa: subida de 30 s hasta 50, 2 minutos sostenidos y bajada de 10 s
      # Datos de entrada: token del usuario dueño; multipart con name "Goku SSJ", description "Edición 2", cost_price "60.50", quantity "3" e is_public "true"
    # Resultado esperado
    Entonces cada respuesta es 200 con id igual al del ítem, name "Goku SSJ", cost_price 60.5, quantity 3 e is_public true
    Y el percentil 95 es menor a 1000 ms
    Y el percentil 99 es menor a 2000 ms
    Y los errores son menos del 1 %
