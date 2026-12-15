# language: es
# Script: showcase
# Umbrales del requerimiento (RF-05 sección 5): p95 < 300 ms y errores < 1 %.
# Preparación: RF-06 (POST /api/test/seed) aún no existe; por decisión del usuario se prepara por API: se registra "qa_collector" (o se inicia sesión si ya existe) y se crean con POST /api/items los ítems públicos que falten hasta 100, con la imagen placeholder. No se borra ningún dato.
@RF05 @HU-RF05-04
Característica: Carga de GET /api/showcase/{username}

  # ID: TC-LOAD-RF05-04-001
  # Tipo: Carga
  # Técnica: Rendimiento
  @TC-LOAD-RF05-04-001 @CA-01 @CA-02 @carga @smoke @riesgo-medio
  Escenario: Verificar el script y los datos de la vitrina con 1 usuario virtual
    # Precondiciones
    Dado que la aplicación corre en Docker con ENV=test en un equipo local
    Y "qa_collector" tiene 100 ítems públicos con la imagen placeholder
    # Pasos
    Cuando 1 usuario virtual envía GET /api/showcase/qa_collector?page=1&limit=100 durante 30 s con 1 s de pausa
      # Datos de entrada: sin cabecera Authorization
    # Resultado esperado
    Entonces cada respuesta es 200 con "total_public_items" 100, 100 elementos en "items" y sin "cost_price"
    Y el percentil 95 es menor a 300 ms
    Y los errores son menos del 1 %

  # ID: TC-LOAD-RF05-04-002
  # Tipo: Carga
  # Técnica: Rendimiento
  @TC-LOAD-RF05-04-002 @CA-01 @CA-02 @CA-03 @carga @regresion @riesgo-alto
  Escenario: Medir la vitrina con 50 usuarios virtuales concurrentes
    # Precondiciones
    Dado que la aplicación corre en Docker con ENV=test en un equipo local
    Y "qa_collector" tiene 100 ítems públicos con la imagen placeholder
    Y la prueba de humo pasó
    # Pasos
    Cuando los usuarios virtuales envían GET /api/showcase/qa_collector?page=1&limit=100 con 1 s de pausa: subida de 30 s hasta 50, 2 minutos sostenidos y bajada de 10 s
      # Datos de entrada: sin cabecera Authorization
    # Resultado esperado
    Entonces cada respuesta es 200 con "total_public_items" 100, 100 elementos en "items" y sin "cost_price"
    Y el percentil 95 es menor a 300 ms
    Y los errores son menos del 1 %
