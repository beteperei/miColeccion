# language: es
# Script: inventario
# Umbrales propuestos por QA, pendientes de aprobación: ningún requerimiento define umbrales para GET /api/items.
@RF03 @HU-RF03-03
Característica: Carga de GET /api/items

  # ID: TC-LOAD-RF03-03-001
  # Tipo: Carga
  # Técnica: Rendimiento
  @TC-LOAD-RF03-03-001 @CA-03 @carga @smoke @riesgo-medio
  Escenario: Verificar el script y los datos de la búsqueda y el filtro con 1 usuario virtual
    # Precondiciones
    Dado que existen 10 usuarios, cada uno con 100 ítems creados por API antes de medir (20 por categoría y 30 cuyo nombre empieza por "Goku", cost_price "10.50", quantity "1", sin imagen)
    # Pasos
    Cuando 1 usuario virtual envía GET /api/items durante 30 s con 1 s de pausa
      # Datos de entrada: token de uno de los 10 usuarios; las iteraciones alternan el listado y los filtros; en los filtros, search goku, category Figuras y ambos
    # Resultado esperado
    Entonces cada respuesta es 200 con "total_results" 30, 20 o 6 según el filtro y las métricas de los 100 ítems
    Y el percentil 95 es menor a 1000 ms
    Y los errores son menos del 1 %

  # ID: TC-LOAD-RF03-03-002
  # Tipo: Carga
  # Técnica: Rendimiento
  @TC-LOAD-RF03-03-002 @CA-03 @carga @regresion @riesgo-alto
  Escenario: Medir la búsqueda y el filtro con 50 usuarios virtuales concurrentes
    # Precondiciones
    Dado que existen 10 usuarios, cada uno con 100 ítems creados por API antes de medir (20 por categoría y 30 cuyo nombre empieza por "Goku", cost_price "10.50", quantity "1", sin imagen)
    Y la prueba de humo pasó
    # Pasos
    Cuando los usuarios virtuales envían GET /api/items con 1 s de pausa: subida de 30 s hasta 50, 2 minutos sostenidos y bajada de 10 s
      # Datos de entrada: token de uno de los 10 usuarios; las iteraciones alternan el listado y los filtros; en los filtros, search goku, category Figuras y ambos
    # Resultado esperado
    Entonces cada respuesta es 200 con "total_results" 30, 20 o 6 según el filtro y las métricas de los 100 ítems
    Y el percentil 95 es menor a 1000 ms
    Y los errores son menos del 1 %
