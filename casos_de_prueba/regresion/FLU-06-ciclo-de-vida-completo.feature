# language: es
# Módulos: RF-01, RF-02, RF-03, RF-04, RF-05
@REGRESION @E2E @FLU-06
Característica: Ciclo de vida completo del coleccionista

  # ID: TC-REG-FLU06-001
  # Criterios: HU-RF01-01 CA-10; HU-RF02-03 CA-02, CA-03; HU-RF04-03 CA-03, CA-05; HU-RF05-03 CA-01, CA-02, CA-06; HU-RF04-04 CA-03, CA-05; HU-RF01-03 CA-01, CA-02
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-REG-FLU06-001 @e2e @smoke @happy-path @regresion @riesgo-medio @RF-01 @RF-02 @RF-03 @RF-04 @RF-05 @CA-10 @CA-02 @CA-03 @CA-05 @CA-06 @CA-01
  Escenario: Registro, creación, edición, publicación, eliminación y cierre de sesión
    # Precondiciones
    Dado que no existen usuarios en el sistema
    # Pasos
    Cuando el visitante se registra por /register con:
      # Datos de entrada
      | auth-username-input | ana_01          |
      | auth-email-input    | ana@example.com |
      | auth-password-input | Clave123        |
    Y crea el ítem privado "Goku" (Figuras, precio 50.00, cantidad 2) con imagen PNG
    Y edita "Goku" cambiando la cantidad a 3 y activando "item-public-toggle"
    Y un visitante sin sesión abre /showcase/ana_01
    Y "ana_01" elimina "Goku" con confirmación
    Y recarga la vitrina y cierra sesión con "btn-logout"
    Y abre /dashboard
    # Resultado esperado
    Entonces tras registrarse el navegador muestra /dashboard con "metric-total-items" "0"
    Y tras crear "metric-total-investment" muestra "S/ 100.00" y la tarjeta muestra "Privado"
    Y tras editar la tarjeta muestra "Público", cantidad 3 y "metric-total-investment" "S/ 150.00"
    Y la vitrina muestra "Goku" con "Cantidad: 3" y sin precio
    Y tras eliminar "dashboard-empty-state" muestra "Aún no tienes ítems" y la vitrina muestra "showcase-empty-state"
    Y tras cerrar sesión "access_token" no existe y /dashboard redirige a /login
