# language: es
# Módulos: RF-01, RF-02, RF-03, RF-04, RF-05
@REGRESION @E2E @FLU-05
Característica: Aislamiento entre usuarios en dashboard y vitrina

  # ID: TC-REG-FLU05-001
  # Criterios: HU-RF03-01 CA-04; HU-RF03-02 CA-04; HU-RF03-04 CA-01
  # Tipo: Positivo
  # Técnica: Partición de equivalencia
  @TC-REG-FLU05-001 @e2e @happy-path @regresion @riesgo-alto @RF-01 @RF-02 @RF-03 @CA-04 @CA-01
  Escenario: Cada usuario ve solo sus ítems y sus métricas en su dashboard
    # Precondiciones
    Dado que "ana_01" tiene 2 ítems (cantidad 1, precio 5.00 cada uno) y "beto_02" tiene 3 ítems (cantidad 1, precio 10.00 cada uno)
    # Pasos
    Cuando "ana_01" inicia sesión por /login y abre /dashboard
    Y cierra sesión con "btn-logout" y "beto_02" inicia sesión por /login
    # Resultado esperado
    Entonces el dashboard de "ana_01" muestra 2 tarjetas, "metric-total-items" "2" y "metric-total-investment" "S/ 10.00"
    Y el dashboard de "beto_02" muestra 3 tarjetas, "metric-total-items" "3" y "metric-total-investment" "S/ 30.00"
    Y ninguna tarjeta de un usuario aparece en el dashboard del otro

  # ID: TC-REG-FLU05-002
  # Criterios: HU-RF05-01 CA-08; HU-RF05-03 CA-02
  # Tipo: Positivo
  # Técnica: Partición de equivalencia
  @TC-REG-FLU05-002 @e2e @happy-path @regresion @riesgo-alto @RF-04 @RF-05 @CA-08 @CA-02
  Escenario: La vitrina de cada usuario muestra solo sus ítems públicos
    # Precondiciones
    Dado que "ana_01" tiene el ítem público "Goku" y "beto_02" tiene el ítem público "Vegeta"
    # Pasos
    Cuando un visitante sin sesión abre /showcase/ana_01
    Y abre /showcase/beto_02
    # Resultado esperado
    Entonces /showcase/ana_01 muestra solo "Goku" y /showcase/beto_02 muestra solo "Vegeta"
    Y "showcase-header-username" muestra cada username respectivo

  # ID: TC-REG-FLU05-003
  # Criterios: HU-RF04-01 CA-08; HU-RF04-02 CA-04
  # Tipo: Negativo
  # Técnica: Predicción de errores
  @TC-REG-FLU05-003 @e2e @negativo @regresion @riesgo-alto @RF-01 @RF-03 @RF-04 @CA-08 @CA-04
  Escenario: Un usuario no puede modificar ni eliminar el ítem de otro
    # Precondiciones
    Dado que "beto_02" tiene el ítem 9 "Vegeta" (cantidad 2, precio 10.00) y "ana_01" tiene una sesión iniciada en /dashboard
    # Pasos
    Cuando "ana_01" envía por API PUT /api/items/9 con name "Robado" y DELETE /api/items/9 con su token
    Y "beto_02" inicia sesión y abre /dashboard
    # Resultado esperado
    Entonces ambas solicitudes responden 403 con {"detail": "No tienes permiso sobre este ítem"}
    Y el dashboard de "ana_01" no contiene "private-item-card-9"
    Y el dashboard de "beto_02" muestra "Vegeta" con cantidad 2 sin cambios y "metric-total-investment" "S/ 20.00"

  # ID: TC-REG-FLU05-004
  # Criterios: HU-RF05-02 CA-04, CA-08; HU-RF05-03 CA-14
  # Tipo: Negativo
  # Técnica: Tabla de decisión
  @TC-REG-FLU05-004 @e2e @negativo @regresion @riesgo-medio @RF-03 @RF-05 @CA-08 @CA-14
  Escenario: Desactivar la cantidad de un usuario no afecta la vitrina de otro
    # Precondiciones
    Dado que "ana_01" y "beto_02" tienen un ítem público con cantidad 4 y show_quantity true
    # Pasos
    Cuando "ana_01" desactiva "showcase-quantity-toggle" en /dashboard
    Y un visitante sin sesión abre /showcase/ana_01 y /showcase/beto_02
    # Resultado esperado
    Entonces la vitrina de "ana_01" no muestra "showcase-item-quantity-{id}"
    Y la vitrina de "beto_02" muestra "Cantidad: 4"

  # ID: TC-REG-FLU05-005
  # Criterios: HU-RF04-04 CA-03; HU-RF03-02 CA-04; HU-RF05-01 CA-08
  # Tipo: Negativo
  # Técnica: Partición de equivalencia
  @TC-REG-FLU05-005 @e2e @negativo @regresion @riesgo-alto @RF-03 @RF-04 @RF-05 @CA-03 @CA-04 @CA-08
  Escenario: Eliminar el ítem de un usuario no altera las métricas ni la vitrina de otro
    # Precondiciones
    Dado que "ana_01" y "beto_02" tienen cada uno un ítem público (cantidad 1, precio 10.00)
    # Pasos
    Cuando "ana_01" elimina su ítem desde /dashboard con confirmación
    Y "beto_02" inicia sesión y abre /dashboard
    Y un visitante sin sesión abre /showcase/beto_02
    # Resultado esperado
    Entonces "ana_01" ve "dashboard-empty-state" con "Aún no tienes ítems"
    Y "beto_02" conserva su tarjeta, "metric-total-items" "1" y "metric-total-investment" "S/ 10.00"
    Y la vitrina de "beto_02" sigue mostrando su ítem
