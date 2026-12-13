# language: es
# Script: inventario
# Umbrales propuestos por QA, pendientes de aprobación: ningún requerimiento define umbrales para GET /api/items.
@RF03 @HU-RF03-01
Característica: Carga de GET /api/items

  # ID: TC-LOAD-RF03-01-001
  # Tipo: Carga
  # Técnica: Rendimiento
  @TC-LOAD-RF03-01-001 @CA-07 @carga @smoke @riesgo-medio
  Escenario: Verificar el script y los datos de el listado del inventario con 1 usuario virtual
    # Precondiciones
    Dado que existen 10 usuarios, cada uno con 100 ítems creados por API antes de medir (20 por categoría y 30 cuyo nombre empieza por "Goku", cost_price "10.50", quantity "1", sin imagen)
    # Pasos
    Cuando 1 usuario virtual envía GET /api/items durante 30 s con 1 s de pausa
      # Datos de entrada: token de uno de los 10 usuarios; las iteraciones alternan el listado y los filtros; en el listado, sin parámetros y page 2 con limit 50
    # Resultado esperado
    Entonces cada respuesta es 200 con 10 o 50 ítems, "total_results" 100, "metrics.total_items" 100 y "metrics.total_investment" 1050.00
    Y el percentil 95 es menor a 1000 ms
    Y los errores son menos del 1 %

  # ID: TC-LOAD-RF03-01-002
  # Tipo: Carga
  # Técnica: Rendimiento
  @TC-LOAD-RF03-01-002 @CA-07 @carga @regresion @riesgo-alto
  Escenario: Medir el listado del inventario con 50 usuarios virtuales concurrentes
    # Precondiciones
    Dado que existen 10 usuarios, cada uno con 100 ítems creados por API antes de medir (20 por categoría y 30 cuyo nombre empieza por "Goku", cost_price "10.50", quantity "1", sin imagen)
    Y la prueba de humo pasó
    # Pasos
    Cuando los usuarios virtuales envían GET /api/items con 1 s de pausa: subida de 30 s hasta 50, 2 minutos sostenidos y bajada de 10 s
      # Datos de entrada: token de uno de los 10 usuarios; las iteraciones alternan el listado y los filtros; en el listado, sin parámetros y page 2 con limit 50
    # Resultado esperado
    Entonces cada respuesta es 200 con 10 o 50 ítems, "total_results" 100, "metrics.total_items" 100 y "metrics.total_investment" 1050.00
    Y el percentil 95 es menor a 1000 ms
    Y los errores son menos del 1 %
