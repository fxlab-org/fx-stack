---
name: fxverify
description: Revisa en stream el código que escriben los agentes, comprobando lo que hace en cada entrega en vez de leerlo línea por línea. Un modelo de frontera define qué debe cumplir y escribe las pruebas; uno de uso cotidiano programa hasta que pasen, sin poder tocarlas. Al reescribir algo, compara la versión vieja con la nueva. Termina con la lista de lo que sí o sí revisa una persona. Úsalo cuando el usuario pida "revisa en stream", "verifica lo que escribe el agente" o "un modelo escribe las pruebas y otro el código", y en una funcionalidad grande, una reescritura o una migración hecha por agentes.
metadata:
  version: "1.0.0"
---

# fxverify

Un agente escribe código más rápido de lo que una persona lo lee. Aquí se comprueba lo que hace, entrega a entrega, y la persona mira solo lo que de verdad la necesita.

- **Verificador**: un modelo de frontera, el más capaz que tengas. Escribe el contrato y las pruebas y decide si una entrega vale. Si sigues este skill, eres tú.
- **Constructor**: un modelo de uso cotidiano (el que diga el usuario; si no, uno más barato que el tuyo), en un subagente o en otra sesión. Escribe el código. Recibe el encargo, no tu conversación.

Con un solo modelo también sirve si cada papel tiene su propio contexto; dilo en el informe. Hacen falta git y pruebas que se corran desde la terminal. Para un cambio pequeño no compensa.

## Antes de programar

1. Escribe el contrato: reglas numeradas con entrada y resultado, más los errores y los límites. Lo ambiguo se pregunta ahora.
2. Pártelo en entregas pequeñas que se puedan comprobar solas. Decide la **zona** de cada una: los únicos archivos o carpetas que el constructor puede tocar.
3. Escribe la interfaz sin implementar y las pruebas, en archivos aparte del código. Al menos una por regla, con su número en el nombre, y si puedes una que valga para cualquier entrada («el total nunca es negativo») con entradas generadas: suele descubrir reglas que faltan.
4. Guarda fuera del repositorio otro caso distinto por regla. Son las **pruebas reservadas**: el constructor no las ve.
5. Corre las pruebas. Las nuevas deben fallar todas, y por lo que comprueban, no por un import roto. La que ya pasa no prueba nada.
6. Confirma todo en un commit de tu rama de trabajo, el **sello**. Apunta su SHA y cuántas pruebas corrieron.
7. Enseña a la persona el contrato y los casos. Si no está, sigue y déjalo pendiente en el informe.

## En cada entrega

1. Crea dos carpetas desde el sello: la del constructor y una limpia, donde no trabaja nadie.

   ```bash
   git worktree add -b <rama> <constructor> <sello>
   git worktree add --detach <limpia> <sello>
   ```

   Dale al constructor `assets/plantilla-encargo.md` relleno. Mientras trabaja, prepara las pruebas de la entrega siguiente.
2. Cuando haga su commit, compáralo con el sello desde la raíz del repositorio. No debe salir nada:

   ```bash
   git diff --name-status <sello> <commit> -- . ':(exclude)<zona>'
   git diff --name-status <sello> <commit> -- ':(glob)<zona>/**/*.test.*'   # solo si hay pruebas dentro de la zona
   ```

   Compara commits, no la carpeta del constructor: ahí no se ve un cambio que ya confirmó ni uno que le ocultó a git.
3. En la carpeta limpia pasa a ese commit (`git switch --detach <commit>`), instala las dependencias y corre tú las pruebas. No vale que el constructor diga que pasan. Cuenta las que corrieron: si son menos que en el sello o alguna se saltó, es un fallo aunque termine en verde.
4. Si pasan, copia ahí las reservadas, córrelas y bórralas.
5. Lee el diff de la zona solo para buscar trampas, porque algunas pasan todo lo anterior: código que detecta o cambia las pruebas (variables de entorno, el propio `assert`), valores de las pruebas escritos a mano, salidas anticipadas (`exit`), errores tragados, comparadores que siempre dicen que sí.
6. Si algo falla, devuélveselo con la salida de la prueba. De una reservada, solo la regla que incumple, y antes comprueba que la regla lo deja claro: él no puede ver por qué falla.
7. Si todo pasa, une la entrega a tu rama de trabajo. Con las pruebas nuevas, ese es el sello siguiente: vuelve a contar.

Si tu agente deja limitar qué rutas edita el constructor, limítalas a la zona. Evita descuidos, pero no sustituye al paso 2: un comando de terminal se lo salta.

## Si algo se tuerce

- **Tocó algo fuera de su zona o hizo trampa dentro:** la entrega no vale aunque las pruebas pasen. Devuelve al sello lo de fuera con `git checkout <sello> -- <archivos>`, borra lo que añadió, avísale y apúntalo. La primera vez puede ser un descuido, como un formateador; a la segunda, para y cuéntaselo a la persona.
- **Una prueba está mal:** el constructor no la cambia, la señala. Decide con el contrato delante, no con el código. Si la prueba lo contradice, corrígela tú en un commit aparte: es el sello nuevo, el constructor lo une a su rama y se vuelve a correr todo. Si el contrato es ambiguo, decide la persona. Si la prueba está bien, explícale la regla. Nunca la aflojes porque el código no pasa.
- **Una prueba cambia de resultado con el mismo commit:** la prueba está mal.
- **No avanza:** para tras tres vueltas seguidas sin que baje el número de pruebas que fallan, tras diez en una entrega o al llegar al límite que puso el usuario. Entrega lo aprobado y di dónde se atascó.

## Antes de cerrar

1. Prueba las pruebas: en la carpeta limpia, rompe el código a propósito de tres a cinco maneras (invierte una condición, quita una validación, mueve un límite), una cada vez y deshaciendo la anterior. Si ninguna prueba falla, falta una.
2. Si es una reescritura, compara la versión vieja con la nueva como dice `references/reescritura.md`. Que pasen las pruebas no basta.
3. Añade al repositorio las reservadas que cubran algo que las otras no, y quita las carpetas que creaste (`git worktree remove <carpeta>`).
4. Entrega `assets/plantilla-informe.md` relleno.

## Lo que sí o sí revisa una persona

- **El contrato y las pruebas:** si están mal, todo lo demás también. Incluye cada cambio posterior al sello.
- **Lo crítico:** seguridad, permisos, pagos, datos de usuarios, secretos y migraciones o borrados de datos.
- **La arquitectura:** dependencias nuevas, API pública, esquema de datos, servicios nuevos y lo que cueste deshacer.

Decide las rutas de los dos últimos grupos al escribir el contrato y saca la lista con `git diff --name-only <inicio> <final> -- <rutas>`. El resto va en el informe como comprobado por su comportamiento, sin que lo haya leído una persona.

## Restricciones

- No escribas el código del constructor: si lo haces, ya nadie lo comprueba desde fuera.
- No unas nada a la rama principal, no publiques ni despliegues: entrega una rama o un PR con el informe.
- No uses datos personales reales en las pruebas ni en las comparaciones.
- Esto frena atajos, no ataques: el código que no es de confianza se corre en un entorno aislado.
