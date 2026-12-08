# Inventario de colecciones

Desarrollo shift left, un requerimiento a la vez. `RNF-01` y `RF-06` van primero.

Flujo por requerimiento, con los agentes de `.claude/agents/`:

1. `qa-funcional`: historias refinadas y casos funcionales.
2. `desarrollador`: implementación.
3. `qa-automatizador`: pruebas de API, funcionales y de carga.

Estados: `Pendiente`, `En desarrollo`, `Listo para pruebas`, `En pruebas`, `Completada`, `Bloqueada`.

## Al usar los agentes

Los subagentes no pueden preguntar al usuario. Cuando uno devuelva `PREGUNTAS PARA EL USUARIO`:

- Traslada las preguntas al usuario sin resumirlas ni omitir ninguna.
- Nunca respondas ni des un ok en su nombre.
- Reanuda **el mismo agente** con SendMessage, pasando las respuestas tal como las dio.
