# language: es
# Módulos: RF-01, RF-02, RF-03
@REGRESION @E2E @FLU-02
Característica: Crear un ítem con imagen y verlo en el dashboard con métricas y filtros

  # ID: TC-REG-FLU02-001
  # Criterios: HU-RF02-03 CA-02, CA-03; HU-RF03-04 CA-01, CA-04, CA-06; HU-RF03-05 CA-01, CA-02, CA-06
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-REG-FLU02-001 @e2e @smoke @happy-path @regresion @riesgo-alto @RF-02 @RF-03 @CA-02 @CA-03 @CA-01 @CA-04 @CA-06
  Escenario: Crear dos ítems con imagen y ver tarjetas, métricas y filtros actualizados
    # Precondiciones
    Dado que "ana_01" no tiene ítems y tiene una sesión iniciada en /dashboard
    # Pasos
    Cuando crea desde "btn-open-create-modal" el ítem:
      # Datos de entrada
      | item-name-input     | Goku SSJ |
      | item-category-select| Figuras  |
      | item-desc-input     | Edición limitada |
      | item-price-input    | 1234.50  |
      | item-quantity-input | 3        |
      | item-image-input    | foto.png (PNG válido) |
    Y crea el ítem "Vegeta" de la categoría "Cartas" con precio 10.00, cantidad 1 y sin imagen
    Y busca "gok" en "filter-search-input"
    Y borra la búsqueda y elige "Cartas" en "filter-category-select"
    # Resultado esperado
    Entonces tras cada guardado "item-success-msg" muestra "Ítem guardado" y el modal se cierra
    Y la tarjeta de "Goku SSJ" muestra foto, "Figuras", cantidad 3, "S/ 1,234.50" y "Privado", sin descripción
    Y "metric-total-items" muestra "4" (suma de cantidades) y "metric-total-investment" muestra "S/ 3,713.50" sin recargar la página
    Y con la búsqueda "gok" se muestra solo la tarjeta de "Goku SSJ"
    Y con la categoría "Cartas" se muestra solo la tarjeta de "Vegeta" y las métricas conservan sus valores

  # ID: TC-REG-FLU02-002
  # Criterios: HU-RF02-03 CA-03, CA-09; HU-RF03-04 CA-01
  # Tipo: Límite
  # Técnica: Análisis de valores límite
  @TC-REG-FLU02-002 @e2e @edge-case @regresion @riesgo-alto @RF-02 @RF-03 @CA-03 @CA-09 @CA-01
  Esquema del escenario: Aceptar o descartar imágenes en el límite de 5 MB
    # Precondiciones
    Dado que "ana_01" no tiene ítems y tiene una sesión iniciada en /dashboard
    # Pasos
    Cuando abre "btn-open-create-modal", completa los campos obligatorios y elige en "item-image-input" un PNG de <bytes> bytes
    Y pulsa "item-save-btn"
    # Resultado esperado
    Entonces <resultado>

    Ejemplos:
      # Datos de entrada
      | bytes   | resultado |
      | 5242880 | el ítem se guarda, aparece su tarjeta con una foto distinta de "/static/placeholder.png" y "metric-total-items" muestra "1" |
      | 5242881 | "item-error-msg" muestra "La imagen supera el máximo de 5 MB", el archivo se descarta, el ítem se guarda con "/static/placeholder.png" y aparece su tarjeta |

  # ID: TC-REG-FLU02-003
  # Criterios: HU-RF02-03 CA-04, CA-10; HU-RF03-04 CA-08
  # Tipo: Negativo
  # Técnica: Partición de equivalencia
  @TC-REG-FLU02-003 @e2e @negativo @regresion @riesgo-alto @RF-02 @RF-03 @CA-04 @CA-10 @CA-08
  Escenario: Rechazar un precio negativo sin crear el ítem y guardar tras corregirlo
    # Precondiciones
    Dado que "ana_01" no tiene ítems y tiene una sesión iniciada en /dashboard
    # Pasos
    Cuando abre "btn-open-create-modal" y completa nombre "Goku", categoría "Figuras" y precio "-1"
    Y pulsa "item-save-btn"
    Y corrige el precio a "50.00" y pulsa "item-save-btn"
    # Resultado esperado
    Entonces tras el primer guardado "item-error-msg" muestra "Revisa el campo precio", el modal sigue abierto con lo escrito y "dashboard-empty-state" muestra "Aún no tienes ítems"
    Y tras corregir se crea el ítem y "metric-total-items" muestra "1" y "metric-total-investment" muestra "S/ 50.00"

  # ID: TC-REG-FLU02-004
  # Criterios: HU-RF02-03 CA-09, CA-15
  # Tipo: Negativo
  # Técnica: Partición de equivalencia
  @TC-REG-FLU02-004 @e2e @negativo @regresion @riesgo-medio @RF-02 @RF-03 @CA-09 @CA-15
  Esquema del escenario: Descartar un archivo no permitido y guardar el ítem con la imagen por defecto
    # Precondiciones
    Dado que "ana_01" no tiene ítems y tiene una sesión iniciada en /dashboard
    # Pasos
    Cuando abre "btn-open-create-modal", completa los campos obligatorios y elige en "item-image-input" <archivo>
    Y pulsa "item-save-btn"
    # Resultado esperado
    Entonces "item-error-msg" muestra "Formato de imagen no soportado" al elegir el archivo
    Y el ítem se guarda con "image_url" "/static/placeholder.png" y su tarjeta aparece en el dashboard

    Ejemplos:
      # Datos de entrada
      | archivo |
      | un GIF  |
      | un PDF  |

  # ID: TC-REG-FLU02-005
  # Criterios: HU-RF02-03 CA-06; HU-RF01-02 CA-05
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-REG-FLU02-005 @e2e @negativo @regresion @riesgo-alto @RF-01 @RF-02 @RF-03 @CA-06 @CA-05
  Escenario: Una sesión vencida con el formulario abierto redirige a /login sin crear el ítem
    # Precondiciones
    Dado que "ana_01" no tiene ítems y tiene una sesión iniciada en /dashboard con el formulario de registro abierto y completo
    # Pasos
    Cuando el token de "access_token" se reemplaza por uno con "exp" en el pasado
    Y pulsa "item-save-btn"
    Y vuelve a iniciar sesión con email "ana@example.com" y password "Clave123"
    # Resultado esperado
    Entonces "access_token" se borra de localStorage y el navegador muestra /login
    Y tras iniciar sesión "dashboard-empty-state" muestra "Aún no tienes ítems"
