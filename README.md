# Jardín de Criaturas Lógicas

Juego de exploración y gestión de una reserva natural. Organiza las ocho criaturas en cuatro jardines desde un mapa 2D Pixel Art; SWI-Prolog valida las ubicaciones, distribuciones y desafíos.

## Requisitos

- SWI-Prolog (probado con SWI-Prolog 11.0.1), con sus bibliotecas HTTP incluidas.
- Navegador moderno con soporte para Canvas y módulos JavaScript.
- No requiere Node.js, npm ni dependencias externas.

Ejecuta los comandos desde la raíz del proyecto.

## Iniciar el juego gráfico

```bash
swipl -q -s src/api.pl -g api:iniciar -t halt
```

Abre <http://127.0.0.1:8080/> en el navegador. La bienvenida permite comenzar en jardín libre o entrar directamente al desafío «Primera Visita»; desde «Menú» puedes regresar y continuar o cambiar de modalidad sin perder la partida actual. Para detener el servidor, pulsa `Ctrl+C` en la terminal. La API solo escucha en la interfaz local.

Selecciona una criatura en el bestiario y pulsa el recinto del mapa para asignarla. Musgo, el enano del jardín, presenta las pistas y los resultados de las validaciones de Prolog. Cambia entre jardín libre y desafío; consulta los rasgos, las capacidades y las condiciones del bioma en el panel lateral. Los botones permiten revisar una distribución parcial o completa, pedir una pista al solucionador y consultar sus soluciones. La música ambiental comienza automáticamente; si el navegador bloquea el audio automático, se inicia con el primer clic o pulsación de tecla.

La lógica de dominio permanece en Prolog. El cliente web presenta el mundo y envía las validaciones al servidor local; `src/juego.pl` sigue disponible como interfaz de consola alternativa.

### Interfaz de consola alternativa

```bash
swipl -s src/juego.pl -g iniciar -t halt
```

En el menú, escribe el número de la opción y pulsa Enter. No necesitas escribir puntos finales; en los catálogos puedes usar un número o el nombre de la criatura/jardín.

### Ejemplo para superar «Primera Visita»

En el cliente gráfico, selecciona las criaturas y asígnalas a los jardines. La distribución válida que completa el encargo es:

```text
Ajolote -> Bosque
Garza -> Laguna
Ciervo -> Bosque
Zorro -> Bosque
Gecko -> Terrario rocoso
Tortuga -> Terrario rocoso
Conejo -> Pradera
Erizo -> Pradera
```

Pulsa «Validar desafío»; Prolog confirma la victoria solo si la distribución completa y el encargo son válidos.

## Ejecutar las pruebas

```bash
swipl -s tests/pruebas.pl -g run_tests -t halt
```

La suite PlUnit cubre el catálogo, ubicaciones adecuadas e inadecuadas, validación parcial y completa, recolección de errores, capacidad, convivencia, búsqueda, unicidad de soluciones y victoria del desafío.

Las pruebas de integración de la API levantan un servidor HTTP local en el puerto `18881`; ejecútalas en un entorno que permita enlaces de loopback:

```bash
swipl -s tests/pruebas_api.pl -g run_tests -t halt
```

Comprueban el estado/catálogo, los archivos web, validaciones inválidas y válidas, el desafío y la respuesta del solucionador.

## Estructura

- `src/datos.pl`: catálogo, orden canónico, reglas informativas y escenario.
- `src/reglas.pl`: validación de ubicaciones, distribuciones y desafíos.
- `src/solucionador.pl`: búsqueda recursiva con poda por el validador.
- `src/juego.pl`: presentación, navegación y lectura de consola.
- `src/api.pl`: servidor HTTP local y traducción entre JSON y predicados Prolog.
- `web/index.html`, `web/styles.css`: estructura y presentación del cliente.
- `web/js/app.js`: selección, estado de interfaz, música ambiental generada con Web Audio y llamadas a la API.
- `web/js/world.js`: renderizado Canvas del mapa y sus elementos pixel art.
- `web/assets/creatures-atlas.png`: atlas de sprites de las ocho criaturas.
- `tests/pruebas.pl`: suite automatizada PlUnit.
- `tests/pruebas_api.pl`: pruebas HTTP de integración.
- `INFORME.md`: explicación académica de la implementación.
