# language: es
# Umbrales aprobados por el usuario; no figuran en los requerimientos.
@RF01 @HU-RF01-01
Característica: Carga de POST /api/auth/register

  # ID: TC-LOAD-RF01-01-001
  # Tipo: Carga
  # Técnica: Rendimiento
  @TC-LOAD-RF01-01-001 @CA-01 @carga @smoke @riesgo-medio
  Escenario: Verificar el script y los datos de el registro con 1 usuario virtual
    # Precondiciones
    Dado que la API responde y los usernames generados no existen
    # Pasos
    Cuando 1 usuario virtual envía POST /api/auth/register durante 30 s con 1 s de pausa
      # Datos de entrada: username y email únicos por petición, password "Clave123"
    # Resultado esperado
    Entonces cada respuesta es 201 con el username enviado y un access_token
    Y el percentil 95 es menor a 1000 ms
    Y los errores son menos del 1 %

  # ID: TC-LOAD-RF01-01-002
  # Tipo: Carga
  # Técnica: Rendimiento
  @TC-LOAD-RF01-01-002 @CA-01 @carga @regresion @riesgo-alto
  Escenario: Medir el registro con 50 usuarios virtuales concurrentes
    # Precondiciones
    Dado que la API responde y los usernames generados no existen
    Y la prueba de humo pasó
    # Pasos
    Cuando los usuarios virtuales envían POST /api/auth/register con 1 s de pausa: subida de 30 s hasta 50, 2 minutos sostenidos y bajada de 10 s
      # Datos de entrada: username y email únicos por petición, password "Clave123"
    # Resultado esperado
    Entonces cada respuesta es 201 con el username enviado y un access_token
    Y el percentil 95 es menor a 1000 ms
    Y los errores son menos del 1 %
