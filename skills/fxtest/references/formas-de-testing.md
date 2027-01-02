# Formas de testing: cuál añadir y cuándo

La base son los tests de integración para endpoints y los unitarios para lógica con ramas. Las demás se añaden por un motivo concreto, no por tenerlas todas.

| Forma | Qué encuentra | Úsala cuando | No compensa |
| --- | --- | --- | --- |
| Unitaria | Un cálculo o una regla mal hechos | Hay ramas de verdad: precios, fechas, permisos, parsers | Código que solo llama a otro |
| Integración | Piezas que no encajan: ruta, validación, permisos, consulta | Cada endpoint o trabajo en segundo plano, contra una base de datos real desechable | Con todo simulado: prueba los dobles, no tu código |
| De extremo a extremo (e2e) | Un recorrido roto | De tres a cinco recorridos que no pueden fallar: entrar, pagar, la acción principal | Una por pantalla: son lentas y frágiles |
| Por propiedades | Entradas que nadie pensó y reglas que faltan | Algo se cumple con cualquier entrada: ida y vuelta da lo mismo, el total nunca es negativo, repetir no cambia nada | La propiedad repite la implementación |
| Instantánea (snapshot) | Un cambio inesperado en una salida | La salida es pequeña y estable, y alguien lee la diferencia: un correo, una consulta, un archivo de configuración | HTML o JSON enormes: se aceptan sin mirar |
| De contrato | Un servicio que rompe a quien lo usa | Los dos lados se despliegan por separado: app móvil, SDK, otro equipo | Un solo despliegue con tipos compartidos |
| De mutación | Tests que pasan aunque el código esté mal | Lógica crítica, y solo en los archivos que cambian | Todo el repositorio en cada commit, o como nota que alcanzar |
| Comparación (vieja contra nueva) | Lo que cambia sin querer al reescribir | Reescritura, migración o código heredado sin tests | Funcionalidad nueva: no hay con qué comparar |
| Fuzzing | Caídas y bloqueos con entradas hostiles | Código que lee archivos o formatos de fuera | Reglas de negocio |
| Visual | Estilos rotos | Diseño estable que comparten muchas pantallas | Diseño que aún cambia |
| De carga | Lentitud o caídas con muchos usuarios | Hay una cifra que cumplir | «A ver cuánto aguanta» |

## Qué añadir según lo que tocas

- **Dinero, permisos o fechas:** unitarios más una propiedad, y mutación en ese archivo antes de darlo por bueno.
- **Un parser o un formato:** la propiedad de ida y vuelta; fuzzing si la entrada viene de fuera.
- **Una reescritura:** las dos versiones con las mismas entradas, reales y límite, y se comparan las salidas.
- **Una API que usan otros:** contrato.
- **Una pantalla:** pruébala en el navegador; e2e solo si es uno de los recorridos que no pueden fallar.

## Sin herramientas nuevas

Usa el ejecutor de tests que ya tenga el proyecto y pregunta antes de añadir una dependencia. Dos formas se hacen a mano:

- **Propiedades:** un bucle con entradas generadas por un azar de semilla fija, que muestre la entrada que falla.
- **Mutación:** invierte una condición, quita una validación o mueve un límite, una cosa cada vez. Si ningún test falla, falta uno.

Si el proyecto ya acepta una herramienta:

- Propiedades: fast-check (JS/TS), Hypothesis (Python), proptest (Rust), jqwik (Java), rapid (Go).
- Mutación: StrykerJS (JS/TS), mutmut (Python), cargo-mutants (Rust), PIT (Java), gremlins (Go), Stryker.NET (C#).
- Contrato: Pact entre servicios, Schemathesis a partir de un OpenAPI.
- E2e y visual: Playwright.
- Fuzzing: `go test -fuzz`, cargo-fuzz (Rust), Atheris (Python), Jazzer (Java).
- Carga: k6.
