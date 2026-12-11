# Informe del proyecto: Jardín de Criaturas Lógicas

## Resumen

Jardín de Criaturas Lógicas es un juego de restricciones implementado en SWI-Prolog. El jugador distribuye ocho criaturas entre cuatro jardines. Cada criatura tiene necesidades de hábitat, alimento, actividad, espacio y convivencia; cada jardín ofrece condiciones y capacidad determinadas. El programa permite revisar ubicaciones y distribuciones, explicar los errores encontrados y buscar una distribución que satisfaga las reglas.

La lógica del dominio está escrita en Prolog. El proyecto ofrece una interfaz de consola y una interfaz web local conectada a Prolog mediante una API HTTP. La interfaz web presenta el catálogo y un mapa interactivo; la API convierte las solicitudes del navegador en consultas a los predicados de validación y búsqueda.

## Objetivos

- Representar el catálogo del mundo como hechos.
- Expresar como reglas lógicas los requisitos de alojamiento y convivencia.
- Validar ubicaciones y distribuciones parciales o completas, informando los errores detectados.
- Buscar distribuciones válidas mediante recursión y retroceso de Prolog.
- Permitir consultar y jugar desde consola o navegador.
- Demostrar el uso de hechos, reglas, unificación, recursión, recolección de resultados y *backtracking*.

## Modelo del mundo

El catálogo contiene ocho criaturas: ajolote, garza, ciervo, zorro, gecko, tortuga, conejo y erizo. Sus hechos incluyen hábitat requerido, dieta, actividad diurna o nocturna, tamaño y temperamento. Los cuatro jardines son laguna, bosque, terrario rocoso y pradera. Cada uno define los hábitats y alimentos disponibles, si tiene iluminación y refugio, y su capacidad.

La dieta se conecta con el alimento requerido mediante hechos `alimento_dieta/2`: las criaturas herbívoras requieren hojas, las carnívoras insectos y las omnívoras fruta. Así, el dato del alimento no se repite en cada criatura. El orden de las criaturas y la lista de jardines también están declarados en la base de conocimiento.

Las reglas comprueban que el jardín ofrezca el hábitat y alimento requeridos, que satisfaga las necesidades de iluminación o refugio, y que la asignación respete la capacidad. Las criaturas grandes ocupan dos unidades; las pequeñas y medianas, una. También se comprueban las parejas incompatibles declaradas y que dos criaturas territoriales no compartan jardín. El desafío disponible, «Primera Visita», requiere ubicar la garza en la laguna.

## Organización del programa

- `src/datos.pl` declara criaturas, jardines, alimentos, incompatibilidades, reglas informativas, orden canónico y desafío.
- `src/reglas.pl` implementa la validación de ubicaciones, distribuciones y desafíos, junto con los mensajes de error.
- `src/solucionador.pl` genera distribuciones con búsqueda recursiva y consulta al validador para descartar propuestas parciales inválidas.
- `src/juego.pl` proporciona el menú y la interacción por consola.
- `src/api.pl` sirve los recursos web y expone endpoints HTTP locales que reutilizan las reglas y el solucionador de Prolog.
- `web/` contiene la página, estilos, cliente JavaScript y mapa Canvas.
- `tests/` contiene pruebas automatizadas PlUnit para el dominio y la API.

## Validación de ubicaciones y distribuciones

`validar_ubicacion/3` devuelve todos los errores detectables para una pareja criatura-jardín. Por ejemplo, el ajolote es nocturno y la laguna no tiene refugio, por lo que esa ubicación incumple la regla de refugio. Si comparte la laguna con la garza, también se informa la incompatibilidad declarada entre ambos.

`validar_distribucion/3` tiene dos modos. En modo parcial, comprueba las asignaciones existentes, sin tratar como error las criaturas aún no ubicadas. En modo completo, también informa las criaturas ausentes y repetidas. Ambos modos revisan referencias desconocidas, adecuación del jardín, convivencia y capacidad. Los errores se recolectan y ordenan antes de devolverlos, en vez de detenerse en el primero.

`validar_desafio/3` exige una distribución completa y válida, además de cada requisito particular del escenario. Por eso una distribución parcial, aunque no tenga errores locales, no puede superar el desafío.

En la interfaz web, las asignaciones inválidas se conservan en el mapa para que el jugador pueda examinar el estado y corregirlo. La validación de Prolog devuelve los motivos detectados y la interfaz los muestra en el registro de respuestas. Durante la comprobación del juego, al colocar el ajolote en la laguna mientras la garza también estaba allí, aparecieron tanto la falta de refugio como la incompatibilidad entre las criaturas.

## Búsqueda declarativa

`solucion/1` toma el orden canónico de criaturas y prueba para cada una los jardines declarados. La regla recursiva `generar/4` construye una lista de términos `ubicacion(Criatura, Jardin)`. En cada paso se valida la distribución parcial; si viola una regla, esa rama falla. `member/2` ofrece alternativas y permite que Prolog retroceda para probar otro jardín.

Cuando todas las criaturas están asignadas, el solucionador realiza una validación completa. La lista sigue siempre el orden de criaturas declarado en los datos, de modo que las mismas asignaciones no se producen otra vez solo por cambiar el orden de construcción. `soluciones/1` usa `findall/3` para recopilar todas las respuestas obtenidas al buscar.

La búsqueda no lee una solución precalculada. Al ejecutar el solucionador con el catálogo actual, se obtuvo **una distribución válida**:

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

Esta es la única solución encontrada con los datos y reglas actuales. El predicado está preparado para enumerar las respuestas de la búsqueda, pero no se debe afirmar que el catálogo actual produce varias soluciones.

## Interfaces y flujo de uso

La interfaz de consola presenta un menú para consultar el bestiario, los jardines y las reglas, revisar ubicaciones, planificar distribuciones, pedir una solución, enumerar soluciones e iniciar el desafío.

La interfaz web empieza con una pantalla de bienvenida y permite entrar al jardín libre o a «Primera Visita». El jugador selecciona una criatura y luego un recinto del mapa. Musgo, un enano del jardín, presenta los mensajes y pistas basados en los resultados de Prolog. El panel muestra las características de cada criatura y las condiciones del jardín; las acciones permiten validar el estado parcial o completo, pedir una pista y consultar las soluciones. La victoria del desafío solo aparece cuando Prolog valida la distribución completa y el requisito de la garza en la laguna.

La API escucha en `127.0.0.1`, por lo que está destinada a ejecutarse localmente. Recibe y devuelve JSON, pero delega las reglas de negocio a `reglas.pl` y la búsqueda a `solucionador.pl`; el cliente JavaScript no duplica esas reglas. La página también incluye música ambiental generada con la API Web Audio del navegador. El servidor puede iniciarse con:

```bash
swipl -q -s src/api.pl -g api:iniciar -t halt
```

Luego se abre `http://127.0.0.1:8080/`. La consola alternativa se inicia con:

```bash
swipl -s src/juego.pl -g iniciar -t halt
```

## Comprobaciones realizadas

La suite `tests/pruebas.pl` ejecutó **15 pruebas, todas aprobadas**. Incluye el catálogo, ubicaciones adecuadas e inadecuadas, recolección de varios errores, distribuciones parciales y completas, capacidad, convivencia, solución válida, orden canónico y reglas del desafío.

La suite `tests/pruebas_api.pl` ejecutó **6 pruebas de integración, todas aprobadas**. Comprobó el estado y los catálogos, la entrega de la página, los módulos JavaScript y el sprite, la respuesta de validación de ubicación, la validación de una distribución completa, el desafío y la respuesta del solucionador.

También se probó el recorrido en navegador: la página inicial abrió, el modo libre mostró las ocho criaturas y los cuatro jardines, la pista cargó una solución, la validación completa confirmó su validez, una ubicación incorrecta presentó sus errores y «Primera Visita» anunció el desafío superado con una distribución que cumplía el encargo.

Las pruebas de integración requieren permiso para abrir un puerto local. En este entorno, se ejecutaron después de permitir esa operación. Las pruebas y el recorrido descritos son comprobaciones realizadas; no sustituyen pruebas en todos los navegadores o sistemas operativos.

## Relación con la programación declarativa

El proyecto representa conocimiento con hechos y expresa condiciones mediante reglas. La unificación aparece cuando las variables de predicados como `criatura/6` y `jardin/6` se vinculan con los valores de los hechos que satisfacen una consulta. La recursión construye la distribución asignando una criatura en cada paso. El *backtracking* explora jardines alternativos cuando una asignación parcial no es válida. `findall/3` reúne las soluciones o los errores producidos por distintas respuestas de una consulta.

La interfaz solicita resultados y muestra las respuestas de Prolog; no implementa por su cuenta el criterio de validez. Esta separación permite probar las reglas sin depender de la interacción gráfica o de consola.

## Alcance y limitaciones

La especificación inicial describía una versión mínima de consola y excluía una aplicación web. La implementación actual mantiene la consola y amplía esa propuesta con una interfaz web local y una API HTTP. Esta diferencia debe tenerse en cuenta al explicar el alcance aprobado del proyecto.

El catálogo contiene ocho criaturas, cuatro jardines y un desafío. La búsqueda actual devuelve una sola distribución válida. La partida web se mantiene en el estado activo de la página y no se guarda en almacenamiento persistente; recargar la página reinicia las asignaciones. La música puede comenzar tras la primera interacción si el navegador bloquea la reproducción automática.

## Conclusión

El proyecto implementa un juego funcional de distribución bajo restricciones, con reglas y búsqueda en SWI-Prolog, dos interfaces y pruebas automatizadas. Las comprobaciones realizadas confirman el flujo principal de validación y resolución, incluida la victoria del desafío. La demostración académica puede centrarse en cómo los hechos describen el mundo, cómo las reglas detectan conflictos y cómo el solucionador usa recursión y *backtracking* para encontrar una distribución válida.
