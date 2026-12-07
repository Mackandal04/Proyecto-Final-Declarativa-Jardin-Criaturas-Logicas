# Especificación del proyecto — Jardín de Criaturas Lógicas

**Estado:** especificación base para el desarrollo  
**Lenguaje previsto:** SWI-Prolog  
**Plataforma prevista:** consola  
**Alcance:** versión mínima jugable para un proyecto académico individual

> Esta especificación consolida la descripción inicial y el alcance recogido en `PLAN_DIARIO_JARDIN_CRIATURAS_LOGICAS.md`. Fija una base implementable para el proyecto. Los datos concretos del catálogo podrán ajustarse durante el desarrollo, siempre que respeten las reglas y criterios definidos aquí.

## 1. Descripción del proyecto

Jardín de Criaturas Lógicas es un juego de lógica desarrollado en Prolog, en el que el jugador deberá organizar un conjunto de criaturas ficticias en diferentes jardines, teniendo en cuenta sus características y las restricciones de convivencia establecidas.

Cada criatura poseerá atributos como hábitat, dieta, comportamiento y necesidades ambientales. Por su parte, los jardines tendrán características y condiciones específicas que determinarán qué criaturas pueden habitarlos.

El sistema será capaz de evaluar las distribuciones propuestas por el jugador, verificando si cumplen todas las reglas y restricciones del juego. Adicionalmente, permitirá generar automáticamente distribuciones válidas mediante mecanismos de búsqueda lógica.

El proyecto utilizará conceptos fundamentales de la programación declarativa, particularmente hechos, reglas, unificación, validación de restricciones y búsqueda con retroceso (*backtracking*), aprovechando las capacidades de Prolog para representar conocimiento y encontrar soluciones a problemas lógicos.

## 2. Objetivos

### Objetivo general

Desarrollar un juego de consola en Prolog que permita construir, validar y resolver distribuciones de criaturas ficticias en jardines sujetos a restricciones explícitas.

### Objetivos específicos

- Representar criaturas, jardines y sus propiedades mediante hechos.
- Expresar las condiciones de alojamiento y convivencia mediante reglas lógicas.
- Validar una ubicación individual y una distribución completa, informando todos los motivos de invalidez encontrados.
- Implementar búsquedas que permitan obtener una distribución válida y enumerar todas las distribuciones válidas usando recursión y retroceso de Prolog.
- Ofrecer una interfaz de consola sencilla para consultar el mundo del juego y utilizar el validador y el solucionador.
- Explicar con ejemplos cómo el proyecto emplea hechos, reglas, unificación, recursión y *backtracking*.

## 3. Mecánicas del juego

### Ciclo principal

1. El jugador consulta las criaturas, los jardines y las reglas disponibles.
2. El jugador propone un jardín para una criatura o presenta una distribución completa.
3. El jugador puede examinar la distribución parcial en cualquier momento; el sistema informa todos los errores detectables en las asignaciones existentes.
4. Cuando se presenta una distribución completa, el sistema verifica además que estén todas las criaturas exactamente una vez.
5. Si hay incumplimientos, el sistema comunica todos los motivos comprensibles.
6. El jugador puede ajustar la propuesta o solicitar al solucionador una distribución válida.

### Modalidades del juego

El juego tendrá dos modalidades:

- **Desafíos:** el jugador resuelve escenarios definidos, con una distribución que debe completar y condiciones de victoria verificables. Los desafíos pueden agruparse por dificultad; el catálogo y las reglas son compartidos.
- **Construcción libre:** el jugador asigna las criaturas a los jardines sin un escenario preseleccionado. Puede validar la distribución en cualquier momento y pedir ayuda al solucionador.

Ambas modalidades usan el mismo modelo de criaturas, jardines y restricciones. La diferencia está en el objetivo de la sesión, no en reglas duplicadas.

### Mecánicas incluidas en el alcance mínimo

- Consultar el catálogo de criaturas y jardines.
- Consultar las reglas del mundo.
- Evaluar una ubicación propuesta.
- Validar una distribución parcial o completa.
- Solicitar una solución generada por Prolog o enumerar las distribuciones válidas sin duplicados.
- Iniciar un desafío o una sesión de construcción libre.

El plan diario propone un menú numerado. No se requiere interpretar lenguaje natural, mantener una partida persistente ni incorporar puntuación en la versión mínima.

## 4. Reglas y restricciones

### Principios confirmados

- Una distribución debe respetar las características de cada criatura y las condiciones de cada jardín.
- La validación debe basarse en reglas explícitas y la búsqueda debe poder producir una distribución válida.
- El juego debe poder explicar por qué una propuesta es inválida.

### Atributos funcionales

Un atributo se incluirá solo si afecta una regla, una consulta útil o la presentación necesaria para tomar una decisión en el juego. El catálogo inicial tendrá ocho criaturas y cuatro jardines.

**Criaturas:**

- Hábitat requerido: `agua`, `bosque`, `roca` o `pradera`.
- Dieta: `herbivora`, `carnivora` u `omnivora`; determina qué jardines con recursos alimentarios son adecuados.
- Actividad: `diurna` o `nocturna`; determina si se necesita iluminación o refugio.
- Tamaño: `pequena`, `mediana` o `grande`; se usa para calcular el espacio consumido.
- Temperamento: `pacifica` o `territorial`; interviene en restricciones de convivencia.

**Jardines:**

- Hábitats disponibles: una criatura solo satisface su requisito de hábitat si el jardín declara ese mismo tipo de hábitat.
- Alimentos disponibles: conjunto de categorías de alimento. Cada criatura declara una categoría de alimento que puede consumir; su dieta determina esa categoría. El jardín debe ofrecerla para que la criatura pueda habitarlo.
- Iluminación: valor `si`/`no`; toda criatura diurna requiere `si`, mientras que una nocturna no impone requisito de iluminación.
- Refugio: valor `si`/`no`; toda criatura nocturna requiere `si`, mientras que una diurna no impone requisito de refugio.
- Capacidad expresada en unidades de espacio.

Las necesidades de iluminación y refugio son independientes: una criatura nocturna puede vivir en un jardín sin iluminación si tiene refugio y cumple sus demás requisitos; una diurna puede vivir sin refugio si tiene iluminación y cumple el resto. El proyecto no modela ciclos día/noche ni condiciones ambientales adicionales.

Para evitar ambigüedad entre dieta y recursos concretos, cada criatura tendrá un alimento requerido (por ejemplo, fruta, hojas o insectos), y cada jardín declarará los alimentos que ofrece. La etiqueta de dieta se conserva solo si puede derivarse de ese alimento o mostrarse en una consulta; no se usarán categorías dietéticas sin efecto en la adecuación.

No se añadirán atributos descriptivos sin uso funcional en las reglas o en una consulta del jugador.

### Reglas concretas del modelo inicial

La primera versión implementará estas once reglas del mundo, además de las condiciones de integridad de una distribución completa:

1. Cada criatura debe aparecer exactamente una vez en una distribución completa.
2. Cada ubicación debe referirse a una criatura y a un jardín existentes.
3. El jardín debe ofrecer el hábitat requerido por la criatura.
4. El jardín debe disponer del recurso alimentario requerido por la dieta de la criatura.
5. Una criatura nocturna debe contar con refugio.
6. Una criatura diurna debe contar con iluminación.
7. Una criatura grande consume dos unidades de capacidad; una mediana o pequeña consume una.
8. La suma del espacio requerido no puede exceder la capacidad del jardín.
9. Las parejas declaradas incompatibles no pueden compartir jardín.
10. Las criaturas territoriales no pueden compartir jardín con otra criatura territorial.
11. Cada desafío puede imponer condiciones adicionales sobre ubicaciones concretas; todas deben cumplirse para superar ese desafío.

Las incompatibilidades específicas y los datos de recursos/capacidad se declararán en la base de conocimiento. El conjunto inicial de hechos deberá ser consistente y permitir al menos una distribución válida. Los desafíos pueden añadir restricciones sin cambiar las reglas generales del mundo. La exigencia de que una distribución completa cumpla todas las reglas aplicables corresponde al validador y a los criterios de aceptación, no es una regla adicional del mundo.

### Distribuciones parciales y completas

- Una distribución parcial contiene cero o más asignaciones. Su validación comprueba cada asignación existente, los requisitos del jardín, las incompatibilidades entre criaturas ya ubicadas y la capacidad acumulada. La ausencia de criaturas todavía no asignadas no constituye un error en este modo.
- Una distribución completa debe incluir todas las criaturas conocidas exactamente una vez, sin criaturas o jardines desconocidos, y satisfacer todas las restricciones de asignación, convivencia y capacidad.
- Los desafíos solo se consideran superados con una distribución completa válida que cumpla también las condiciones particulares del escenario.
- La construcción libre permite validar estados parciales y completos. Una distribución completa incorrecta se reporta como inválida junto con todos sus errores detectados.

### Restricciones de alcance

- No incluir interfaz gráfica, aplicación web o móvil, cuentas, red ni base de datos.
- Mantener el catálogo en un tamaño que permita comprender y probar las reglas; ocho criaturas y cuatro jardines son la propuesta inicial.
- No ampliar el mundo antes de validar el solucionador y el flujo de juego mínimo.
- Evitar condiciones ambiguas o que no puedan expresarse como consultas comprobables en Prolog.

## 5. Arquitectura propuesta

La arquitectura separa el conocimiento del juego, las reglas, la búsqueda y la interacción con la persona:

```text
src/
├── datos.pl          % Hechos sobre criaturas y jardines
├── reglas.pl         % Adecuación, compatibilidad y validación
├── solucionador.pl   % Búsqueda de distribuciones válidas
└── juego.pl          % Menú y entrada/salida de consola
tests/
└── pruebas.pl        % Pruebas automatizadas con plunit
README.md             % Requisitos y guía de ejecución
INFORME.md            % Explicación académica
```

Esta estructura es una propuesta tomada del plan de trabajo y puede ajustarse al definir los módulos y sus dependencias. Las reglas de negocio deben permanecer separadas de la entrada y salida de consola. El solucionador debe consultar esas reglas, no duplicar una versión distinta de ellas.

## 6. Requisitos técnicos

- Implementación en SWI-Prolog.
- Uso de hechos para los datos del mundo y reglas para sus relaciones y restricciones.
- Solucionador basado en consultas, recursión y *backtracking*; las soluciones no deben estar precalculadas.
- Representación canónica: una distribución completa es una lista de asignaciones `ubicacion(Criatura, Jardin)`, ordenada según el orden único de criaturas declarado en los datos. El solucionador genera cada criatura una sola vez y en ese orden, por lo que cambiar el orden de las asignaciones no crea otra solución.
- Predicados de lógica separados de las operaciones de lectura y escritura de consola.
- Interfaz de consola con menú numerado y manejo razonable de opciones inválidas.
- Identificadores internos simples, en minúsculas y con guiones bajos, sin espacios ni tildes.
- Pruebas automatizadas con `plunit` para soluciones válidas y restricciones incumplidas.
- Comandos previstos desde la raíz del proyecto:

```bash
swipl -s src/juego.pl -g iniciar -t halt
swipl -s tests/pruebas.pl -g run_tests -t halt
```

## 7. Funcionalidades previstas

### Obligatorias para la primera versión jugable

1. Listar criaturas y mostrar sus atributos relevantes.
2. Listar jardines y mostrar sus condiciones y capacidad.
3. Consultar o presentar las reglas del juego.
4. Validar la ubicación de una criatura y explicar el resultado.
5. Validar una distribución parcial y una completa, explicando todos los errores detectados.
6. Generar y mostrar una distribución válida, o enumerar todas las distribuciones válidas sin duplicados mediante búsqueda lógica.
7. Ejecutar pruebas automatizadas para las reglas y el solucionador.

### Mejoras opcionales, sujetas al tiempo

- Niveles de dificultad.
- Puntuación por intentos.
- Guardar y cargar una partida.
- Narrativa o arte ASCII adicional.

Las mejoras opcionales no forman parte del criterio de aceptación de la primera versión.

## 8. Criterios de aceptación

La primera versión se considera aceptable cuando:

- El juego inicia desde el comando documentado y presenta un menú utilizable.
- Se pueden consultar las criaturas, jardines y reglas definidas.
- Una ubicación admisible se reconoce como válida y una ubicación inadmisible devuelve todos los motivos aplicables.
- La validación de una distribución parcial detecta todos los errores de sus asignaciones actuales sin marcar como error las criaturas aún no ubicadas.
- La validación de una distribución completa detecta además criaturas ausentes o repetidas y todas las violaciones de hábitat, alimentación, convivencia y capacidad.
- Un desafío solo se supera al presentar una distribución completa válida que cumpla sus condiciones particulares.
- `solucion(Distribucion)` encuentra una distribución completa válida mediante búsqueda en Prolog.
- `soluciones(Distribuciones)` permite enumerar las distribuciones válidas en representación canónica, sin duplicados debidos al orden de asignación; la interfaz ofrece opción de obtener una y opción de enumerarlas.
- Las modalidades de desafío y construcción libre pueden iniciarse y comparten el mismo validador.
- Las pruebas cubren al menos una solución completa y cuatro casos inválidos representativos.
- El README explica requisitos, ejecución del juego y ejecución de pruebas.
- El informe relaciona el código existente con hechos, reglas, unificación, recursión y *backtracking*, sin atribuir al programa capacidades no implementadas.

## 9. Notas de implementación

- La enumeración de todas las soluciones puede ser costosa si el catálogo crece. Se mantendrá el tamaño inicial acotado y la consola podrá mostrar resultados de manera incremental.
- El validador debe recolectar todos los incumplimientos sin cortar la búsqueda tras el primero. La representación de errores debe permitir explicar qué criatura o jardín está implicado.
- El orden canónico de criaturas se declara una sola vez en los datos y se usa para generar y comparar distribuciones. No se deben generar permutaciones de una misma asignación como soluciones distintas.
- La implementación del modo desafío requiere representar los escenarios como datos; no debe introducir reglas duplicadas en la interfaz.
- Los nombres y valores concretos del catálogo se fijarán en `src/datos.pl`. Deben respetar el modelo funcional y conservar al menos una solución válida.
