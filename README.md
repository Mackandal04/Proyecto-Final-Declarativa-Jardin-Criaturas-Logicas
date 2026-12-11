# 🌿🦊 Jardín de Criaturas Lógicas

![Captura del juego Jardín de Criaturas Lógicas](web/assets/captura-juego.jpg)

¡Bienvenido a una reserva donde cada criatura necesita encontrar su lugar! Explora un mapa 2D de estilo **pixel art** y organiza ocho criaturas en cuatro jardines teniendo en cuenta sus necesidades y su convivencia.

Detrás del juego, **SWI-Prolog** comprueba tus decisiones y busca distribuciones válidas mediante reglas y búsqueda lógica. Puedes jugar desde el navegador o usar la interfaz alternativa de consola.

---

## ✨ Características destacadas

| 🌱 Componente | 🎮 ¿Qué puedes hacer? |
|---|---|
| **Reserva natural** | Explorar el mapa, consultar el bestiario y asignar criaturas a los jardines. |
| **Jardín libre** | Construir y revisar tu propia distribución a tu ritmo. |
| **Desafío** | Resolver «Primera Visita» cumpliendo las reglas y las condiciones del escenario. |
| **Validación lógica** | Revisar distribuciones parciales o completas y conocer los errores detectados. |
| **Solucionador** | Pedir una pista o consultar distribuciones válidas generadas por Prolog. |
| **Musgo y música** | Recibir pistas del enano del jardín y acompañar la partida con música ambiental. |

---

## 🧩 ¿Cómo se juega?

1. Elige **jardín libre** o el desafío **Primera Visita** en la bienvenida.
2. Selecciona una criatura en el bestiario y pulsa un recinto del mapa para asignarla.
3. Consulta sus rasgos y las condiciones y capacidades de los jardines en el panel lateral.
4. Revisa tu distribución y ajusta las ubicaciones si Prolog encuentra problemas.
5. Si necesitas ayuda, pide una pista o consulta las soluciones del solucionador.

Para superar un desafío necesitas una distribución **completa y válida** que también cumpla sus condiciones. Desde **Menú** puedes regresar a la bienvenida y continuar o cambiar de modalidad sin perder la partida actual.

Las reglas consideran, entre otras cosas, el hábitat y alimento de cada criatura, la iluminación o el refugio que necesita, la capacidad del jardín y la convivencia entre criaturas.

---

## 🛠️ Requisitos e instalación

- **SWI-Prolog**, con sus bibliotecas HTTP incluidas. El proyecto se ha probado con la versión 11.0.1.
- Un navegador moderno con soporte para **Canvas** y módulos JavaScript.
- No necesitas Node.js, npm ni dependencias externas.

Ejecuta los siguientes comandos desde la raíz del proyecto.

### 🌐 Iniciar el juego gráfico

```bash
swipl -q -s src/api.pl -g api:iniciar -t halt
```

Abre [http://127.0.0.1:8080/](http://127.0.0.1:8080/) en el navegador. La API escucha únicamente en la interfaz local. Para detener el servidor, pulsa `Ctrl+C` en la terminal.

La música ambiental intenta comenzar automáticamente; si el navegador bloquea el audio, se inicia con el primer clic o pulsación de tecla.

### 💻 Interfaz de consola alternativa

```bash
swipl -s src/juego.pl -g iniciar -t halt
```

Escribe el número de una opción y pulsa Enter. No necesitas escribir puntos finales; en los catálogos puedes usar un número o el nombre de la criatura o jardín.

<details>
<summary>🌟 Ver una solución para «Primera Visita»</summary>

Selecciona las criaturas y asígnalas a los jardines de esta forma:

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

Después pulsa **Validar desafío**.

</details>

---

## 🧪 Pruebas

Las pruebas con PlUnit comprueban el catálogo, las ubicaciones, las distribuciones parciales y completas, la recolección de errores, la capacidad, la convivencia, la búsqueda, la unicidad de soluciones y la victoria del desafío:

```bash
swipl -s tests/pruebas.pl -g run_tests -t halt
```

Las pruebas de integración comprueban la API HTTP y los archivos web. Levantan un servidor local en el puerto `18881`, por lo que necesitan un entorno que permita conexiones de loopback:

```bash
swipl -s tests/pruebas_api.pl -g run_tests -t halt
```

---

## 📂 Estructura del proyecto

```text
├── src/
│   ├── datos.pl          # Criaturas, jardines y escenario
│   ├── reglas.pl         # Validación y restricciones
│   ├── solucionador.pl   # Búsqueda de distribuciones válidas
│   ├── juego.pl          # Interfaz de consola
│   └── api.pl            # Servidor HTTP local
├── web/
│   ├── index.html        # Estructura del cliente
│   ├── styles.css        # Estilos
│   ├── js/               # Interacción, audio y mapa Canvas
│   └── assets/           # Sprites de las criaturas
├── tests/
│   ├── pruebas.pl        # Pruebas de lógica con PlUnit
│   └── pruebas_api.pl    # Pruebas de integración HTTP
├── PROJECT_SPEC.md       # Especificación base
├── INFORME.md            # Explicación académica
└── README.md
```

La lógica del juego está en Prolog; el cliente web presenta el mundo y envía las consultas al servidor local. El solucionador reutiliza las reglas de validación para buscar soluciones.

---

## 🧠 Programación declarativa

El proyecto utiliza **hechos y reglas** para representar el conocimiento del jardín, y **unificación, recursión y backtracking** para consultar las restricciones y buscar distribuciones. Encontrarás una explicación más detallada en [INFORME.md](INFORME.md).
