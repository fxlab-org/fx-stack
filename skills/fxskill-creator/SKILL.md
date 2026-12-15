---
name: fxskill-creator
description: Crea o mejora skills de agente (carpeta con SKILL.md del estándar Agent Skills) cortos, de una sola tarea, con límites claros y versionados. Úsalo cuando el usuario pida crear, reducir, dividir o revisar un skill, o convertir en skill un proceso que acaba de enseñarte.
metadata:
  version: "2.0.0"
---

# fxskill-creator

Un skill es una carpeta `<nombre>/SKILL.md`: frontmatter con `name` y `description`, y debajo las instrucciones. Opcionales: `assets/` (plantillas y ejemplos), `scripts/` (código que se ejecuta) y `references/` (documentación larga que solo se lee cuando hace falta).

## Pasos

1. **Parte del proceso real del usuario.** Si dice que te va a enseñar los pasos, solo anótalos uno a uno, sin crear nada hasta que termine. Si no, pregunta lo mínimo: qué hace, cuándo se usa, qué cambia en cada uso (una URL, un archivo) y qué entrega.
2. **Uno por tarea.** Si el proceso hace dos cosas, propone dos skills. Si además quiere el flujo completo, crea un skill orquestador que solo enumere los otros en orden; los skills no se llaman entre sí.
3. **Nombre, descripción y versión.** `name`: minúsculas, números y guiones, máximo 64 caracteres, igual que la carpeta, y que diga lo que hace. `description`: qué hace y cuándo usarlo, máximo 1024 caracteres; es lo único que el agente lee al arrancar para decidir si lo activa. `metadata.version`: versión semántica entre comillas, empezando en `"1.0.0"`.
4. **Cuerpo corto.** Pasos numerados en imperativo, genéricos (sin código del proyecto salvo que sea imprescindible), sin explicar lo obvio ni repetir. Usa `assets/plantilla-skill.md`.
5. **Herramientas.** Nombra las que necesita (CLI, MCP, navegador) y el acceso mínimo con que debe usarlas.
6. **Salida siempre igual.** Si el resultado tiene un formato fijo (reporte, documento), guarda una plantilla o un ejemplo de entrada y salida en `assets/` y referéncialo por nombre en los pasos.
7. **Límites.** Añade la sección `## Restricciones` con lo que nunca debe hacer y cuándo debe preguntar antes de actuar.
8. **Dónde guardarlo.** De un proyecto: `.claude/skills/<nombre>/` (o `.agents/skills/<nombre>/`) en el repo. Personal: en el repo donde el usuario versiona sus skills, enlazado o copiado a `~/.claude/skills`, `~/.agents/skills` y `~/.config/opencode/skills`. Si no está claro, pregunta. Opcional: si el usuario usa un gestor de proyectos que sincroniza los skills del repo (p. ej. FX Planner con `fxc skills sync`), recuérdale sincronizarlo.
9. **Recórtalo.** Reléelo, quita cada línea que no cambie el comportamiento y enséñale el resultado al usuario.

Para un orquestador usa `assets/plantilla-orquestador.md`.

## Al mejorar un skill

- Si falló, corrige solo la parte que falló.
- Si creció de más, redúcelo a los pasos que el usuario pidió.
- Si hace varias cosas, divídelo como en el paso 2.
- Sube `metadata.version` en cada cambio: parche (`1.0.1`) si corriges o aclaras, menor (`1.1.0`) si añades un paso u opción, mayor (`2.0.0`) si cambia lo que recibe o entrega, o deja de hacer algo. Si no tenía versión, ponle `"1.0.0"`.

## Restricciones

- No generes un skill largo de una vez: empieza por lo mínimo y deja que crezca con el uso.
- No añadas pasos, herramientas ni permisos que el usuario no pidió.
- No sobrescribas un skill existente sin enseñar el cambio y preguntar.
- No incluyas secretos, tokens, correos ni rutas personales.
