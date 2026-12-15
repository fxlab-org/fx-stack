---
name: fxcommit
description: Create a commit with a good short message and push it to the current branch. Use when the user asks to "commit", "commit and push" or invokes /fxcommit.
metadata:
  version: "1.0.0"
---

# fxcommit

1. Ejecuta `git status`.
2. Añade los cambios al stage.
3. Actualiza la versión del proyecto: si es un proyecto web, sube la versión de `package.json` según el alcance de los cambios.
4. Crea un commit con un mensaje corto y descriptivo. No añadas `Co-Authored-By: Claude` y no uses `git commit --amend`.
5. Haz push a la rama actual.
