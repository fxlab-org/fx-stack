# Comparar la versión vieja con la nueva

Para una reescritura, una migración o un cambio interno que no debe notarse desde fuera. La versión vieja es la referencia: hace cosas que ninguna prueba cuenta.

## Pasos

1. Deja la vieja intacta en su carpeta: `git worktree add --detach <carpeta> <commit>`.
2. Junta las entradas en un archivo, una por línea en JSON: reales grabadas (sin datos personales), casos límite (vacío, nulo, otro tipo, un campo que falta, enorme, negativo, acentos) y generadas con una semilla fija. Las generadas solas no bastan: varían lo que el generador sabe variar.
3. Escribe un adaptador de pocas líneas por versión: lee ese archivo, llama al código y escribe otro con una línea JSON por entrada, con su número y el resultado o el tipo de error. Así da igual que cambie el lenguaje, y el número evita que el diff empareje líneas iguales de entradas distintas. Los adaptadores y las entradas son del verificador: quedan fuera de la zona del constructor.
4. Corre las dos y compara. Cada línea que sale es una entrada donde se separan:

   ```bash
   git diff --no-index --unified=0 vieja.jsonl nueva.jsonl
   ```

5. Agrupa las diferencias por causa, no por cantidad: un solo error puede dar miles de líneas. Arregla la causa de la primera y repite.
6. Cierra cada causa de una de estas formas:
   - error de la nueva: vuelve al constructor, con una prueba que lo cubra;
   - error de la vieja: decide la persona, porque alguien puede depender de él;
   - aceptada: se apunta con su motivo.
7. Termina cuando no quede ninguna diferencia sin explicar.

## Cuidado con

- **El formato:** los dos adaptadores escriben igual los números, las fechas y los acentos, o saldrán diferencias que no lo son.
- **Lo que cambia en cada corrida** (fecha, ids, azar, red, la respuesta de un modelo de IA): grábalo una vez y dale lo mismo a las dos. Si no se puede, ignora ese campo en ambas y dilo en el informe.
- **Los efectos:** solo una de las dos escribe, cobra o envía. La otra va contra una copia de los datos o un doble que apunta lo que habría hecho, y eso también se compara.
- **Un servicio:** levanta las dos en puertos distintos, cada una con su copia de los datos, y mándales las mismas peticiones en el mismo orden.
- **Las pruebas traducidas:** revisa que ninguna comprobación quedó más floja que en la original.
- **Igual no es bueno:** la comparación premia que coincida, no que esté bien hecho. El diseño lo revisa una persona.

## En producción

Solo si la persona lo aprueba: la vieja responde, la nueva recibe una copia de la petición sin efectos y se registra en qué punto se separan, no el contenido. El tráfico se pasa poco a poco, con la vieja lista para volver.

Anthropic pasó así su API de mensajes a Rust: la versión nueva pasaba cerca del 98 % de sus pruebas, pero con peticiones reales lo que preparaba para el modelo solo era igual al de la vieja en una cuarta parte ([Migrating our Messages API to Rust](https://www.anthropic.com/research/migrating-api-to-rust)).
