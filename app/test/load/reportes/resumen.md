# Resultado de pruebas de carga
Fecha: 2026-12-10 · URL: http://host.docker.internal:8000 (entorno local) · Equipo: Apple M5, 10 CPU, 32 GB, macOS 27.0.1 · k6 v2.4.0 (imagen `grafana/k6`) · Requerimiento: RF-02 · Modo: completo

| Endpoint | Escenario | VUs | Peticiones | Req/s | Promedio | p95 | Máximo | Errores | Resultado |
|----------|-----------|-----|------------|-------|----------|-----|--------|---------|-----------|
| `POST /api/items` sin imagen | Humo | 1 | 15 | 0,39 | 9 ms | 11 ms | 12 ms | 0 % | Cumple |
| `POST /api/items` con imagen de 50 KB | Humo | 1 | 15 | 0,39 | 10 ms | 13 ms | 13 ms | 0 % | Cumple |
| `POST /api/items` sin imagen | Carga | 50 | 3439 | 20,4 | 22 ms | 60 ms | 114 ms | 0 % | Cumple |
| `POST /api/items` con imagen de 50 KB | Carga | 50 | 3413 | 20,2 | 24 ms | 65 ms | 121 ms | 0 % | Cumple |

Los dos tipos de registro se envían alternados en la misma ejecución (40,6 req/s en conjunto en la carga). Req/s es el promedio de toda la ejecución, incluidas la preparación y las rampas.

## Conclusiones
El registro de ítems cumple p95 < 1000 ms y errores < 1 % con 50 usuarios virtuales, con y sin fotografía. Pasaron las 13 704 comprobaciones de código y contenido. Sin defectos.

## Limitaciones
- Ejecución local: k6, la API y la base comparten el equipo. No representa producción.
- Los umbrales y el perfil los aprobó el usuario; no figuran en RF-02 ni en RNF-01.
- La carga sostiene 50 usuarios durante 2 minutos.
- La fotografía pesa 50 KB: no se midió la carga con imágenes cercanas a 5 MB.
- No se midió el máximo de capacidad (estrés, picos o resistencia).
- Al terminar, con autorización del usuario, se borraron los usuarios e ítems de la base (por SQL, sin RF-06) y los 3428 archivos que generó la carga en `/uploads`.

## Evidencias
`evidencias/rf_02_creaci_n_de_tems_y_subida_de_im_genes/2026-12-10_220353/carga/`
