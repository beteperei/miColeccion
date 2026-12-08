# language: es
@RNF01 @HU-RNF01-01
Característica: Levantar la aplicación completa con un solo comando

  # ID: TC-RNF01-01-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-RNF01-01-001 @CA-02 @happy-path @ui @smoke @riesgo-alto
  Esquema del escenario: Abrir <caso> después de un arranque desde cero
    # Precondiciones
    Dado que no existen imágenes, contenedores ni volúmenes previos del proyecto y no existe "app/.env"
    Y se ejecutó únicamente "docker compose up --build" dentro de "app/"
    Y el servicio "db" está en estado "healthy"
    # Pasos
    Cuando abre "<url>" en el navegador
    # Resultado esperado
    Entonces la respuesta de la página tiene el código 200

    # Datos de entrada
    Ejemplos:
      | url                        | caso          |
      | http://localhost:5173/     | el frontend   |
      | http://localhost:8000/docs | la documentación    |

  # ID: TC-RNF01-01-002
  # Tipo: Positivo
  # Técnica: EP
  @TC-RNF01-01-002 @CA-09 @happy-path @ui @regresion @riesgo-medio
  Escenario: Obtener a través del frontend un archivo servido por el backend
    # Precondiciones
    Dado que la aplicación está levantada
    # Pasos
    Cuando abre "http://localhost:5173/static/placeholder.png" en el navegador
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de la página tiene el código 200
    Y el contenido es idéntico al de "http://localhost:8000/static/placeholder.png"

  # ID: TC-RNF01-01-003
  # Tipo: Negativo
  # Técnica: Transición de estados
  @TC-RNF01-01-003 @CA-07 @negativo @ui @regresion @riesgo-medio
  Escenario: Dejar de mostrar un archivo después de borrar los volúmenes
    # Precondiciones
    Dado que la aplicación está levantada y existe el archivo "foto.png" en "/uploads" del servicio "backend"
    Y se ejecutó "docker compose down -v" y después "docker compose up --build"
    # Pasos
    Cuando abre "http://localhost:5173/static/foto.png" en el navegador
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de la página tiene el código 404
