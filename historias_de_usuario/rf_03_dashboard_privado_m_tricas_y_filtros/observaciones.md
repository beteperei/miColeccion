# Observaciones: RF-03

| ID | Tipo | Fuente (archivo y sección) | Problema | Pregunta a resolver | Historias afectadas | Estado | Decisión |
|----|------|----------------------------|----------|---------------------|---------------------|--------|----------|
| OBS-01 | Vacío | RF-03, sección 3 | `items` no define sus campos, su orden ni si hay paginación | ¿Qué campos y en qué orden? ¿Se pagina? | HU-RF03-01 | Resuelta | Mismos campos que el 201 de RF-02; orden alfabético por `name`; paginado con `page` y `limit` (5, 10, 25 o 50; 10 por defecto); otros valores dan 422; respuesta con `total_results`, `page`, `limit`; selector de tamaño y Anterior/Siguiente, ocultos con 1 página |
| OBS-02 | Vacío | RF-03, sección 4 | No se define qué muestra cada tarjeta | ¿Qué datos muestra la tarjeta? | HU-RF03-04 | Resuelta | Foto, nombre, categoría, cantidad, precio por unidad y etiqueta Público/Privado |
| OBS-03 | Ambigüedad | RF-03, secciones 2 y 3 | No se dice si las métricas cambian al filtrar | ¿Métricas del total o de lo filtrado? | HU-RF03-02, HU-RF03-03 | Resuelta | Siempre sobre todo el inventario |
| OBS-04 | Ambigüedad | RF-03, sección 2 | La búsqueda no define tildes, espacios en los extremos ni caracteres comodín | ¿"goku" encuentra "Gokú"? | HU-RF03-03 | Resuelta | Ignora mayúsculas y tildes (ñ = n), también en el orden; recorta extremos; % y _ son texto |
| OBS-05 | Vacío | RF-03, sección 3 | No se define `category` inválida o vacía | ¿422 o lista vacía? | HU-RF03-03 | Resuelta | 422; vacío equivale a no filtrar |
| OBS-06 | Vacío | RF-03, sección 4 | No se define cuándo se aplica la búsqueda ni las opciones del selector | ¿Al escribir o con botón? ¿Qué opciones tiene? | HU-RF03-05 | Resuelta | Búsqueda 300 ms después de escribir; selector con Todas las categorías y las cinco |
| OBS-07 | Vacío | RF-03, sección 4 | No se define el formato de la inversión y del precio en pantalla | ¿Qué símbolo y formato? | HU-RF03-04 | Resuelta | `S/ 1,234.50` |
| OBS-08 | Vacío | RF-03, sección 4 | No hay estados de inventario vacío ni de búsqueda sin resultados | ¿Qué mensajes y data-testid? | HU-RF03-04, HU-RF03-05 | Resuelta | `dashboard-empty-state` "Aún no tienes ítems" y `dashboard-no-results` "No se encontraron ítems" |
| OBS-09 | Vacío | RF-02 sección 4 y RF-03 | No se define si el dashboard se actualiza al registrar un ítem con filtros activos | ¿Qué se ve tras guardar? | HU-RF03-04 | Resuelta | Se conservan búsqueda, categoría, tamaño y página |
| OBS-10 | Vacío | RF-03, sección 4 | No se define el comportamiento ante carga, error 500, sin conexión o 401 | ¿Qué muestra la pantalla? | HU-RF03-04, HU-RF03-05 | Resuelta | "Cargando..."; 500 o sin conexión: `dashboard-error-msg`; 401: borra token y va a /login |
| OBS-11 | Vacío | RF-03, sección 4 y RF-05 | La vitrina no existe todavía y no se define cómo se abre | ¿Misma pestaña o nueva? | HU-RF03-04 | Resuelta | Misma pestaña; el contenido pertenece a RF-05 |
