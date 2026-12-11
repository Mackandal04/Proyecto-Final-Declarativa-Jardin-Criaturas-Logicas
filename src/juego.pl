:- module(juego, [iniciar/0]).

:- use_module(library(readutil)).
:- use_module(datos).
:- use_module(reglas).
:- use_module(solucionador).

iniciar :-
    limpiar_pantalla,
    mostrar_portada,
    catch(bucle_menu, fin_de_entrada, despedida).

bucle_menu :-
    mostrar_menu,
    leer_opcion(Opcion),
    (   Opcion =:= 0
    ->  despedida
    ;   ejecutar_opcion(Opcion),
        nl,
        bucle_menu
    ).

mostrar_portada :-
    nl,
    color([bold, fg(green)], '╔══════════════════════════════════════════════════════════════╗'), nl,
    color([bold, fg(green)], '║'),
    color([bold, fg(yellow)], '       🌿  JARDÍN DE CRIATURAS LÓGICAS  🌿                 '),
    color([bold, fg(green)], '║'), nl,
    color([bold, fg(green)], '╚══════════════════════════════════════════════════════════════╝'), nl,
    color([fg(cyan)], '       Explora los biomas. Encuentra un hogar para cada criatura.'), nl,
    color([fg(white)], '       Observa, planifica y descubre cómo conviven.'), nl.

mostrar_menu :-
    nl,
    separador,
    color([bold, fg(yellow)], '  CAMPAMENTO BASE'), nl,
    separador,
    color([fg(green)], '  EXPLORAR'), nl,
    opcion_menu(1, 'Bestiario de criaturas'),
    opcion_menu(2, 'Mapa de jardines'),
    opcion_menu(3, 'Reglas del ecosistema'),
    nl,
    color([fg(cyan)], '  JUGAR'), nl,
    opcion_menu(4, 'Examinar una ubicacion'),
    opcion_menu(5, 'Planificar una distribucion'),
    opcion_menu(6, 'Pedir una pista: generar una solucion'),
    opcion_menu(7, 'Explorar todas las soluciones'),
    opcion_menu(8, 'Entrar en un desafio'),
    opcion_menu(9, 'Abrir el jardin libre'),
    nl,
    opcion_menu(0, 'Salir del jardin'),
    separador,
    write('  '), color([bold, fg(yellow)], 'Tu eleccion'),
    write(' (numero y Enter): '),
    flush_output(user_output).

opcion_menu(Numero, Texto) :-
    format('  [', []),
    color([bold, fg(cyan)], Numero),
    format(']  ~w~n', [Texto]).

separador :-
    color([fg(green)], '  ────────────────────────────────────────────────────────────'), nl.

ejecutar_opcion(1) :- !, mostrar_criaturas.
ejecutar_opcion(2) :- !, mostrar_jardines.
ejecutar_opcion(3) :- !, mostrar_reglas.
ejecutar_opcion(4) :- !, validar_ubicacion_interactiva.
ejecutar_opcion(5) :- !, validar_distribucion_interactiva.
ejecutar_opcion(6) :- !, mostrar_una_solucion.
ejecutar_opcion(7) :- !, mostrar_todas_soluciones.
ejecutar_opcion(8) :- !, iniciar_desafio.
ejecutar_opcion(9) :- !, iniciar_construccion_libre.

leer_opcion(Opcion) :-
    leer_linea(Texto),
    (   numero_entero(Texto, Opcion), between(0, 9, Opcion)
    ->  true
    ;   mensaje(error, 'No reconozco esa opcion. Elige un numero del 0 al 9.'),
        mostrar_menu,
        leer_opcion(Opcion)
    ).

numero_entero(Texto, Numero) :-
    catch(number_string(Numero, Texto), _, fail),
    integer(Numero).

leer_linea(Texto) :-
    read_line_to_string(user_input, Entrada),
    (   Entrada == end_of_file
    ->  throw(fin_de_entrada)
    ;   normalize_space(string(Recortada), Entrada),
        string_lower(Recortada, Texto)
    ).

leer_eleccion(Titulo, Elementos, Elegido) :-
    mostrar_elecciones(Titulo, Elementos),
    leer_linea(Texto),
    (   resolver_eleccion(Texto, Elementos, Elegido)
    ->  true
    ;   mensaje(error, 'No encuentro esa opcion. Prueba con su numero o nombre.'),
        leer_eleccion(Titulo, Elementos, Elegido)
    ).

mostrar_elecciones(Titulo, Elementos) :-
    nl,
    color([bold, fg(cyan)], Titulo), nl,
    forall(nth1(Numero, Elementos, Elemento),
           (nombre_visible(Elemento, Nombre),
            format('  ', []), color([bold, fg(yellow)], Numero),
            format('  ~s~n', [Nombre]))),
    write('  Escribe un numero o un nombre y pulsa Enter.\n> '),
    flush_output(user_output).

resolver_eleccion(Texto, Elementos, Elegido) :-
    numero_entero(Texto, Numero),
    !,
    nth1(Numero, Elementos, Elegido).
resolver_eleccion(Texto, Elementos, Elegido) :-
    member(Elegido, Elementos),
    atom_string(Elegido, Identificador),
    (   Texto == Identificador
    ;   nombre_visible(Elegido, Nombre),
        string_lower(Nombre, NombreMinuscula),
        Texto == NombreMinuscula
    ),
    !.

nombre_visible(Atom, Visible) :-
    atom_string(Atom, Texto),
    split_string(Texto, "_", "", Partes),
    maplist(capitalizar, Partes, PartesCapitalizadas),
    atomics_to_string(PartesCapitalizadas, " ", Visible).

capitalizar(Texto, Capitalizado) :-
    string_chars(Texto, [Primera|Resto]),
    atom_string(PrimeraAtom, Primera),
    upcase_atom(PrimeraAtom, MayusculaAtom),
    atom_string(Mayuscula, MayusculaAtom),
    atomics_to_string([Mayuscula|Resto], "", Capitalizado).

etiqueta(agua, 'Agua').
etiqueta(bosque, 'Bosque').
etiqueta(roca, 'Roca').
etiqueta(pradera, 'Pradera').
etiqueta(herbivora, 'Herbívora').
etiqueta(carnivora, 'Carnívora').
etiqueta(omnivora, 'Omnívora').
etiqueta(diurna, 'Diurna').
etiqueta(nocturna, 'Nocturna').
etiqueta(pequena, 'Pequeña').
etiqueta(mediana, 'Mediana').
etiqueta(grande, 'Grande').
etiqueta(pacifica, 'Pacífica').
etiqueta(territorial, 'Territorial').
etiqueta(hojas, 'Hojas').
etiqueta(fruta, 'Fruta').
etiqueta(insectos, 'Insectos').
etiqueta(si, 'Sí').
etiqueta(no, 'No').

nombre_dominio(Valor, Nombre) :-
    (etiqueta(Valor, Nombre) -> true ; nombre_visible(Valor, Nombre)).

lista_visible(Valores, Texto) :-
    maplist(nombre_dominio, Valores, Nombres),
    atomics_to_string(Nombres, ', ', Texto).

mostrar_criaturas :-
    encabezado('BESTIARIO', 'Criaturas que esperan un hogar', green),
    forall(criatura(C, Habitat, Dieta, Actividad, Tamano, Temperamento),
           mostrar_ficha_criatura(C, Habitat, Dieta, Actividad, Tamano, Temperamento)),
    mensaje(info, 'Cada ficha muestra los rasgos que determinan donde puede vivir.').

mostrar_ficha_criatura(C, Habitat, Dieta, Actividad, Tamano, Temperamento) :-
    alimento_requerido(C, Alimento),
    nombre_visible(C, Nombre),
    etiqueta(Habitat, HabitatTexto),
    etiqueta(Dieta, DietaTexto),
    etiqueta(Alimento, AlimentoTexto),
    etiqueta(Actividad, ActividadTexto),
    etiqueta(Tamano, TamanoTexto),
    etiqueta(Temperamento, TemperamentoTexto),
    color([fg(green)], '  ╭────────────────────────────────────────────────────╮'), nl,
    format('  │  🐾 ', []), color([bold, fg(yellow)], Nombre), nl,
    format('  │  Hábitat: ~s     Dieta: ~s (~s)~n', [HabitatTexto, DietaTexto, AlimentoTexto]),
    format('  │  Actividad: ~s     Tamaño: ~s     Temperamento: ~s~n',
           [ActividadTexto, TamanoTexto, TemperamentoTexto]),
    color([fg(green)], '  ╰────────────────────────────────────────────────────╯'), nl.

mostrar_jardines :-
    encabezado('MAPA DE JARDINES', 'Explora las condiciones de cada bioma', cyan),
    forall(jardin(J, Habitats, Alimentos, Iluminacion, Refugio, Capacidad),
           mostrar_ficha_jardin(J, Habitats, Alimentos, Iluminacion, Refugio, Capacidad)),
    mensaje(info, 'La capacidad se mide en unidades de espacio disponibles.').

mostrar_ficha_jardin(J, Habitats, Alimentos, Iluminacion, Refugio, Capacidad) :-
    nombre_visible(J, Nombre),
    lista_visible(Habitats, HabitatsTexto),
    lista_visible(Alimentos, AlimentosTexto),
    etiqueta(Iluminacion, IluminacionTexto),
    etiqueta(Refugio, RefugioTexto),
    Restantes is 8 - Capacidad,
    bloques(Capacidad, '▰', Ocupado),
    bloques(Restantes, '▱', Libre),
    string_concat(Ocupado, Libre, Barra),
    color([fg(cyan)], '  ╭──────────────────────────────────────────────────────────────╮'), nl,
    format('  │  🌱 ', []), color([bold, fg(yellow)], Nombre), nl,
    format('  │  Hábitats: ~s~n  │  Alimentos: ~s~n', [HabitatsTexto, AlimentosTexto]),
    format('  │  Luz: ~s     Refugio: ~s~n', [IluminacionTexto, RefugioTexto]),
    format('  │  Capacidad: ', []), color([bold, fg(green)], Barra),
    format('  ~w unidades~n', [Capacidad]),
    color([fg(cyan)], '  ╰──────────────────────────────────────────────────────────────╯'), nl.

bloques(Cantidad, Simbolo, Texto) :-
    length(Lista, Cantidad),
    maplist(=(Simbolo), Lista),
    atomics_to_string(Lista, "", Texto).

encabezado(Titulo, Subtitulo, Color) :-
    nl,
    color([bold, fg(Color)], '╔══════════════════════════════════════════════════════════════╗'), nl,
    format('  '), color([bold, fg(yellow)], Titulo), nl,
    format('  '), color([fg(white)], Subtitulo), nl,
    color([bold, fg(Color)], '╚══════════════════════════════════════════════════════════════╝'), nl.

mostrar_reglas :-
    encabezado('CODIGO DEL ECOSISTEMA', 'Las reglas que mantienen el equilibrio', magenta),
    forall(regla(Numero, Texto),
           (format('  ', []), color([bold, fg(yellow)], Numero),
            format('  ~w~n', [Texto]))).

validar_ubicacion_interactiva :-
    encabezado('EXAMINAR UNA CRIATURA', 'Busca un lugar que responda a sus necesidades', cyan),
    orden_criaturas(Criaturas),
    jardines(Jardines),
    leer_eleccion('¿A quien quieres ubicar?', Criaturas, Criatura),
    leer_eleccion('¿Que jardin quieres examinar?', Jardines, Jardin),
    validar_ubicacion(Criatura, Jardin, Errores),
    mostrar_resultado_ubicacion(Criatura, Jardin, Errores).

mostrar_resultado_ubicacion(Criatura, Jardin, []) :-
    nombre_visible(Criatura, Nombre),
    nombre_visible(Jardin, Lugar),
    format('~n  ~s puede vivir en ~s.~n', [Nombre, Lugar]),
    mensaje(exito, '¡La combinacion es compatible!').
mostrar_resultado_ubicacion(_, _, Errores) :-
    mostrar_errores(Errores).

validar_distribucion_interactiva :-
    encabezado('MESA DE PLANIFICACION', 'Prepara una propuesta y revisa el ecosistema', cyan),
    leer_eleccion('¿Que quieres revisar?', [parcial, completa], Modo),
    construir_distribucion(si, Distribucion),
    validar_distribucion(Distribucion, Modo, Errores),
    mostrar_distribucion(Distribucion),
    mostrar_resultado_distribucion(Errores).

iniciar_construccion_libre :-
    encabezado('JARDIN LIBRE', 'Traza tu propio equilibrio entre especies', green),
    leer_eleccion('¿Que tipo de revision necesitas?', [parcial, completa], Modo),
    construir_distribucion(si, Distribucion),
    validar_distribucion(Distribucion, Modo, Errores),
    mostrar_distribucion(Distribucion),
    mostrar_resultado_distribucion(Errores).

construir_distribucion(PermitirPendientes, Distribucion) :-
    jardines(Jardines),
    orden_criaturas(Criaturas),
    mostrar_jardines_disponibles(Jardines),
    nl,
    color([fg(white)], 'Para cada criatura, escribe el numero o nombre de un jardin.'), nl,
    (   PermitirPendientes == si
    ->  color([fg(white)], 'Pulsa Enter sin escribir nada para dejarla pendiente.'), nl
    ;   true
    ),
    asignar_criaturas(Criaturas, Jardines, PermitirPendientes, [], Distribucion).

mostrar_jardines_disponibles(Jardines) :-
    color([bold, fg(cyan)], 'JARDINES DISPONIBLES'), nl,
    forall(nth1(Numero, Jardines, Jardin),
           (nombre_visible(Jardin, Nombre),
            format('  [', []), color([bold, fg(yellow)], Numero),
            format('] ~s~n', [Nombre]))).

asignar_criaturas([], _, _, Acumulada, Acumulada).
asignar_criaturas([Criatura|Resto], Jardines, PermitirPendientes, Acumulada, Distribucion) :-
    nombre_visible(Criatura, Nombre),
    format('~n  ', []), color([bold, fg(green)], Nombre),
    write('  → Jardin (numero o nombre): '),
    flush_output(user_output),
    leer_linea(Texto),
    (   Texto == "", PermitirPendientes == si
    ->  asignar_criaturas(Resto, Jardines, PermitirPendientes, Acumulada, Distribucion)
    ;   resolver_eleccion(Texto, Jardines, Jardin)
    ->  append(Acumulada, [ubicacion(Criatura, Jardin)], Nueva),
        asignar_criaturas(Resto, Jardines, PermitirPendientes, Nueva, Distribucion)
    ;   mensaje(error, 'Ese jardin no aparece en el mapa. Vuelve a elegir.'),
        asignar_criaturas([Criatura|Resto], Jardines, PermitirPendientes, Acumulada, Distribucion)
    ).

mostrar_distribucion(Distribucion) :-
    nl,
    color([bold, fg(cyan)], 'TU DISTRIBUCION'), nl,
    (   Distribucion == []
    ->  color([fg(white)], '  Todavia no hay criaturas ubicadas.'), nl
    ;   forall(member(ubicacion(Criatura, Jardin), Distribucion),
               (nombre_visible(Criatura, Nombre), nombre_visible(Jardin, Lugar),
                format('  • ~s  →  ~s~n', [Nombre, Lugar])))
    ).

mostrar_resultado_distribucion([]) :-
    mensaje(exito, 'Distribucion valida: el ecosistema esta en equilibrio.'), !.
mostrar_resultado_distribucion(Errores) :-
    mensaje(aviso, 'La propuesta necesita algunos ajustes.'),
    mostrar_errores(Errores).

mostrar_errores(Errores) :-
    forall(member(Error, Errores),
           (descripcion_error(Error, Texto),
            color([bold, fg(red)], '  ✗ '),
            format('~s~n', [Texto]))).

mostrar_una_solucion :-
    encabezado('PISTA DEL EXPLORADOR', 'Una distribucion posible encontrada por el jardin', yellow),
    (   once(solucion(Distribucion))
    ->  mostrar_distribucion(Distribucion),
        mensaje(exito, 'Usa esta pista o crea tu propia distribucion.')
    ;   mensaje(error, 'No se encontro una distribucion valida.')
    ).

mostrar_todas_soluciones :-
    encabezado('MAPA DE SOLUCIONES', 'Recorridos validos por todos los biomas', magenta),
    soluciones(Distribuciones),
    length(Distribuciones, Cantidad),
    format('  El explorador encontro ~w distribuciones validas.~n', [Cantidad]),
    forall(nth1(Indice, Distribuciones, Distribucion),
           (nl, format('  RUTA ', []), color([bold, fg(yellow)], Indice), nl,
            mostrar_distribucion(Distribucion))).

iniciar_desafio :-
    encabezado('DESAFIOS DEL JARDIN', 'Completa el encargo y demuestra tu ingenio', yellow),
    findall(Id, desafio(Id, _), Desafios),
    forall(nth1(Numero, Desafios, Id),
           (desafio(Id, Descripcion), nombre_visible(Id, Nombre),
            format('  [', []), color([bold, fg(yellow)], Numero),
            format('] ~s — ~w~n', [Nombre, Descripcion]))),
    leer_eleccion('Elige un desafio', Desafios, IdElegido),
    desafio(IdElegido, _),
    construir_distribucion(no, Distribucion),
    validar_desafio(IdElegido, Distribucion, Errores),
    mostrar_distribucion(Distribucion),
    (   Errores == []
    ->  mensaje(exito, '¡Desafio superado! El jardin te da la bienvenida.' )
    ;   mensaje(aviso, 'El desafio sigue abierto. Revisa estas pistas:'),
        mostrar_errores(Errores)
    ).

mensaje(exito, Texto) :-
    color([bold, fg(green)], '  ✓ EXITO  '), color([fg(green)], Texto), nl.
mensaje(aviso, Texto) :-
    color([bold, fg(yellow)], '  ⚠ AVISO  '), color([fg(yellow)], Texto), nl.
mensaje(error, Texto) :-
    color([bold, fg(red)], '  ✗ ERROR  '), color([fg(red)], Texto), nl.
mensaje(info, Texto) :-
    color([fg(cyan)], '  ◆ '), color([fg(white)], Texto), nl.

despedida :-
    nl,
    color([bold, fg(green)], '  🌿 Gracias por explorar el jardin. ¡Hasta pronto!'), nl.

color(Estilo, Texto) :-
    stream_property(user_output, tty(true)),
    !,
    codigos_ansi(Estilo, Codigos),
    format('\e[~sm', [Codigos]),
    write(Texto),
    format('\e[0m', []).
color(_, Texto) :-
    write(Texto).

codigos_ansi(Estilos, Codigos) :-
    findall(Codigo,
            (member(Estilo, Estilos), codigo_ansi(Estilo, Codigo)),
            CodigosLista),
    atomics_to_string(CodigosLista, ";", Codigos).

codigo_ansi(bold, "1").
codigo_ansi(fg(black), "30").
codigo_ansi(fg(red), "31").
codigo_ansi(fg(green), "32").
codigo_ansi(fg(yellow), "33").
codigo_ansi(fg(blue), "34").
codigo_ansi(fg(magenta), "35").
codigo_ansi(fg(cyan), "36").
codigo_ansi(fg(white), "37").

limpiar_pantalla :-
    (   stream_property(user_output, tty(true))
    ->  format('\e[2J\e[H', [])
    ;   true
    ).
