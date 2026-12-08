# language: es
@RNF01 @HU-RNF01-03
Característica: Conservar los archivos subidos en un volumen

  # ID: TC-RNF01-03-001
  # Tipo: Positivo
  # Técnica: Transición de estados
  @TC-RNF01-03-001 @CA-02 @happy-path @ui @regresion @riesgo-alto
  Escenario: Mostrar un archivo después de recrear los contenedores
    # Precondiciones
    Dado que la aplicación está levantada y existe el archivo "foto.png" en "/uploads" del servicio "backend"
    Y se ejecutó "docker compose down" y después "docker compose up --build"
    # Pasos
    Cuando abre "http://localhost:5173/static/foto.png" en el navegador
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de la página tiene el código 200
    Y el contenido es idéntico al del archivo copiado antes del reinicio

  # ID: TC-RNF01-03-002
  # Tipo: Positivo
  # Técnica: EP
  @TC-RNF01-03-002 @CA-03 @happy-path @ui @smoke @riesgo-medio
  Escenario: Mostrar un archivo guardado en el volumen
    # Precondiciones
    Dado que la aplicación está levantada y existe el archivo "foto.png" en "/uploads" del servicio "backend"
    # Pasos
    Cuando abre "http://localhost:5173/static/foto.png" en el navegador
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de la página tiene el código 200
    Y el contenido es idéntico al del archivo copiado

  # ID: TC-RNF01-03-003
  # Tipo: Negativo
  # Técnica: EP
  @TC-RNF01-03-003 @CA-04 @negativo @ui @regresion @riesgo-bajo
  Escenario: Responder no encontrado para un archivo inexistente
    # Precondiciones
    Dado que la aplicación está levantada y no existe el archivo "no_existe.png" en "/uploads"
    # Pasos
    Cuando abre "http://localhost:5173/static/no_existe.png" en el navegador
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de la página tiene el código 404

  # ID: TC-RNF01-03-004
  # Tipo: Positivo
  # Técnica: EP
  @TC-RNF01-03-004 @CA-05 @happy-path @ui @regresion @riesgo-medio
  Escenario: Mostrar el placeholder después de un arranque desde cero
    # Precondiciones
    Dado que la aplicación se levantó sin volúmenes previos
    # Pasos
    Cuando abre "http://localhost:5173/static/placeholder.png" en el navegador
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de la página tiene el código 200
    Y se muestra una imagen PNG
