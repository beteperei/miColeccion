# language: es
# Módulos: RF-02, RF-03, RF-04, RF-05
@REGRESION @E2E @FLU-04
Característica: Publicar un ítem y verlo en la vitrina sin precio; ocultarlo o eliminarlo lo retira

  # ID: TC-REG-FLU04-001
  # Criterios: HU-RF02-03 CA-02; HU-RF03-04 CA-03; HU-RF05-03 CA-01, CA-02, CA-03, CA-05
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-REG-FLU04-001 @e2e @smoke @happy-path @regresion @riesgo-alto @RF-02 @RF-03 @RF-05 @CA-02 @CA-03 @CA-01 @CA-05
  Escenario: Un ítem público aparece en la vitrina sin precio y uno privado no aparece
    # Precondiciones
    Dado que "ana_01" tiene una sesión iniciada en /dashboard sin ítems y show_quantity true
    # Pasos
    Cuando crea el ítem público:
      # Datos de entrada
      | item-name-input      | Goku             |
      | item-category-select | Figuras          |
      | item-desc-input      | Edición limitada |
      | item-price-input     | 50.00            |
      | item-quantity-input  | 4                |
      | item-public-toggle   | activado         |
    Y crea el ítem privado "Secreto" con precio 99.00
    Y pulsa "btn-view-showcase"
    Y un visitante sin sesión abre /showcase/ana_01
    # Resultado esperado
    Entonces el navegador muestra /showcase/ana_01 y "showcase-header-username" muestra "ana_01"
    Y existe "showcase-item-card-{id Goku}" con imagen, nombre "Goku", categoría "Figuras", descripción "Edición limitada" y "Cantidad: 4"
    Y no existe la tarjeta del ítem "Secreto"
    Y el HTML de la vitrina no contiene "50.00" como precio ni "cost_price"
    Y el visitante sin sesión no es redirigido a /login

  # ID: TC-REG-FLU04-002
  # Criterios: HU-RF05-02 CA-10, CA-11; HU-RF05-03 CA-14
  # Tipo: Positivo
  # Técnica: Tabla de decisión
  @TC-REG-FLU04-002 @e2e @happy-path @regresion @riesgo-medio @RF-03 @RF-05 @CA-10 @CA-11 @CA-14
  Escenario: Desactivar la cantidad en el dashboard la oculta en la vitrina y reactivarla la muestra
    # Precondiciones
    Dado que "ana_01" tiene una sesión iniciada en /dashboard con el ítem público "Goku" de cantidad 4
    # Pasos
    Cuando desactiva "showcase-quantity-toggle"
    Y un visitante sin sesión abre /showcase/ana_01
    Y "ana_01" reactiva "showcase-quantity-toggle" y el visitante recarga la vitrina
    # Resultado esperado
    Entonces "showcase-quantity-toggle" estaba activado por defecto y "showcase-settings-msg" muestra "Configuración guardada"
    Y con el interruptor desactivado la tarjeta del ítem no contiene "showcase-item-quantity-{id}"
    Y con el interruptor activado la tarjeta contiene "Cantidad: 4"

  # ID: TC-REG-FLU04-003
  # Criterios: HU-RF04-03 CA-05; HU-RF05-03 CA-02, CA-06
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-REG-FLU04-003 @e2e @happy-path @regresion @riesgo-alto @RF-03 @RF-04 @RF-05 @CA-05 @CA-02 @CA-06
  Escenario: Cambiar un ítem entre privado y público lo agrega y lo retira de la vitrina
    # Precondiciones
    Dado que "ana_01" tiene una sesión iniciada en /dashboard con el ítem privado "Goku"
    # Pasos
    Cuando edita "Goku" activando "item-public-toggle" y guarda
    Y un visitante sin sesión abre /showcase/ana_01
    Y "ana_01" edita "Goku" desactivando "item-public-toggle" y guarda, y el visitante recarga la vitrina
    # Resultado esperado
    Entonces tras activar el toggle la etiqueta de la tarjeta es "Público" y la vitrina muestra "showcase-item-card-{id}"
    Y tras desactivarlo la etiqueta es "Privado" y la vitrina muestra "showcase-empty-state" con "Este coleccionista aún no tiene ítems públicos"

  # ID: TC-REG-FLU04-004
  # Criterios: HU-RF04-04 CA-03; HU-RF05-03 CA-02, CA-06
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-REG-FLU04-004 @e2e @happy-path @regresion @riesgo-alto @RF-03 @RF-04 @RF-05 @CA-03 @CA-02 @CA-06
  Escenario: Eliminar un ítem público lo retira de la vitrina
    # Precondiciones
    Dado que "ana_01" tiene una sesión iniciada en /dashboard con los ítems públicos "Goku" y "Vegeta"
    # Pasos
    Cuando elimina "Goku" con "btn-delete-item-{id}" y "btn-confirm-delete"
    Y un visitante sin sesión abre /showcase/ana_01
    Y "ana_01" elimina "Vegeta" y el visitante recarga la vitrina
    # Resultado esperado
    Entonces tras eliminar "Goku" la vitrina muestra solo "showcase-item-card-{id Vegeta}"
    Y tras eliminar "Vegeta" la vitrina muestra "showcase-empty-state" con "Este coleccionista aún no tiene ítems públicos"

  # ID: TC-REG-FLU04-005
  # Criterios: HU-RF05-03 CA-07, CA-08, CA-15
  # Tipo: Negativo
  # Técnica: Partición de equivalencia
  @TC-REG-FLU04-005 @e2e @negativo @regresion @riesgo-medio @RF-01 @RF-05 @CA-07 @CA-15
  Esquema del escenario: La vitrina distingue usuarios inexistentes y normaliza mayúsculas en la URL
    # Precondiciones
    Dado que "ana_01" está registrada y tiene un ítem público
    # Pasos
    Cuando un visitante sin sesión abre /showcase/<ruta>
    # Resultado esperado
    Entonces <resultado>

    Ejemplos:
      # Datos de entrada
      | ruta      | resultado |
      | ANA_01    | "showcase-header-username" muestra "ana_01" |
      | no_existe | "showcase-not-found" muestra "Vitrina no encontrada" |
