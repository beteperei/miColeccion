# language: es
@RNF01 @HU-RNF01-02
Característica: Consultar la documentación de la API

  # ID: TC-RNF01-02-001
  # Tipo: Positivo
  # Técnica: EP
  @TC-RNF01-02-001 @CA-01 @happy-path @ui @smoke @riesgo-medio
  Escenario: Mostrar Swagger UI con el documento OpenAPI cargado
    # Precondiciones
    Dado que la aplicación está levantada con ENV igual a "development"
    # Pasos
    Cuando abre "http://localhost:8000/docs" en el navegador
      # Datos de entrada: Ninguno
    # Resultado esperado
    Entonces la respuesta de la página tiene el código 200
    Y se muestra la interfaz de Swagger UI con el título de la API
    Y no se muestra ningún error de carga del documento OpenAPI

  # ID: TC-RNF01-02-002
  # Tipo: Negativo
  # Técnica: EP
  @TC-RNF01-02-002 @CA-03 @negativo @ui @regresion @riesgo-alto
  Esquema del escenario: Ocultar <caso> en producción
    # Precondiciones
    Dado que la aplicación está levantada con ENV igual a "production" y JWT_SECRET igual a "clave-de-prueba-produccion"
    # Pasos
    Cuando abre "<url>" en el navegador
    # Resultado esperado
    Entonces la respuesta de la página tiene el código 404

    # Datos de entrada
    Ejemplos:
      | url                                | caso                  |
      | http://localhost:8000/docs         | Swagger UI            |
      | http://localhost:8000/openapi.json | el documento OpenAPI  |
