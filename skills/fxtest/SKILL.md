---
name: fxtest
description: Reglas para escribir y correr tests sin que la suite crezca sin control. Usar al añadir tests, al terminar una funcionalidad o cuando la suite se vuelve lenta.
metadata:
  version: "1.1.0"
---

# fxtest

Los tests crecen con las funcionalidades, no sin límite.

## Qué escribir

- Endpoint nuevo: el caso que funciona, el de sin sesión o sin permiso, la validación principal y el no encontrado principal. No cada combinación.
- Bug arreglado: un test que lo reproduce.
- Unitarios solo para lógica pura con ramas reales (parsers, mapeos, reglas). No para cableado.
- Si un archivo ya cubre el módulo, amplíalo; no crees otro que repita casos.
- Comprueba comportamiento (status, mensaje, campos clave), no la implementación ni snapshots enormes.
- Si con eso no basta (dinero, permisos, un formato que viene de fuera, una reescritura, una API que usan otros), elige otra forma de testing con `references/formas-de-testing.md`.

## Cuándo correr

- Mientras trabajas: solo los archivos afectados.
- Antes de subir una funcionalidad terminada: la suite completa.

## Mantener

- Si un test fija un bug a propósito, al arreglarlo conviértelo en el test del comportamiento correcto.
- Si la suite tarda o se repite, poda: fusiona duplicados y borra los tests que ya no aportan.
