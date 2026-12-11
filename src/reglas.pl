:- module(reglas, [alimento_requerido/2, validar_ubicacion/3,
                  validar_distribucion/3, validar_desafio/3,
                  descripcion_error/2]).

:- use_module(datos).

alimento_requerido(Criatura, Alimento) :-
    criatura(Criatura, _, Dieta, _, _, _),
    alimento_dieta(Dieta, Alimento).

% Devuelve todos los problemas detectables para una ubicacion.
validar_ubicacion(Criatura, Jardin, Errores) :-
    findall(Error, error_ubicacion(Criatura, Jardin, Error), SinOrden),
    sort(SinOrden, Errores).

error_ubicacion(C, _, criatura_desconocida(C)) :-
    \+ criatura(C, _, _, _, _, _).
error_ubicacion(_, J, jardin_desconocido(J)) :-
    \+ jardin(J, _, _, _, _, _).
error_ubicacion(C, J, habitat_incompatible(C, J, Habitat, Disponibles)) :-
    criatura(C, Habitat, _, _, _, _),
    jardin(J, Disponibles, _, _, _, _),
    \+ member(Habitat, Disponibles).
error_ubicacion(C, J, alimento_no_disponible(C, J, Alimento)) :-
    alimento_requerido(C, Alimento),
    jardin(J, _, Alimentos, _, _, _),
    \+ member(Alimento, Alimentos).
error_ubicacion(C, J, necesita_refugio(C, J)) :-
    criatura(C, _, _, nocturna, _, _),
    jardin(J, _, _, _, no, _).
error_ubicacion(C, J, necesita_iluminacion(C, J)) :-
    criatura(C, _, _, diurna, _, _),
    jardin(J, _, _, no, _, _).

% El modo parcial omite ausencias; el completo exige cada criatura una vez.
validar_distribucion(Distribucion, Modo, Errores) :-
    (   is_list(Distribucion), memberchk(Modo, [parcial, completa])
    ->  findall(Error, error_distribucion(Distribucion, Modo, Error), SinOrden),
        sort(SinOrden, Errores)
    ;   Errores = [entrada_invalida(Distribucion, Modo)]
    ).

error_distribucion(Distribucion, _, asignacion_invalida(Elemento)) :-
    member(Elemento, Distribucion),
    (   nonvar(Elemento), Elemento = ubicacion(_, _)
    ->  fail
    ;   true
    ).
error_distribucion(Distribucion, _, Error) :-
    asignacion_distribucion(Distribucion, C, J),
    validar_ubicacion(C, J, Errores),
    member(Error, Errores).
error_distribucion(Distribucion, _, criatura_repetida(C, Cantidad)) :-
    asignacion_distribucion(Distribucion, C, _),
    frecuencia_criatura(Distribucion, C, Cantidad),
    Cantidad > 1.
error_distribucion(Distribucion, completa, criatura_ausente(C)) :-
    orden_criaturas(Criaturas),
    member(C, Criaturas),
    frecuencia_criatura(Distribucion, C, 0).
error_distribucion(Distribucion, _, convivencia_incompatible(A, B, J)) :-
    parejas_en_jardin(Distribucion, A, B, J),
    incompatibles(A, B).
error_distribucion(Distribucion, _, territoriales_comparten_jardin(A, B, J)) :-
    parejas_en_jardin(Distribucion, A, B, J),
    criatura(A, _, _, _, _, territorial),
    criatura(B, _, _, _, _, territorial).
error_distribucion(Distribucion, _, capacidad_excedida(J, Usado, Capacidad)) :-
    jardin(J, _, _, _, _, Capacidad),
    findall(Espacio, (asignacion_distribucion(Distribucion, C, J), espacio(C, Espacio)), Espacios),
    sum_list(Espacios, Usado),
    Usado > Capacidad.

frecuencia_criatura(Distribucion, C, Cantidad) :-
    findall(J, asignacion_distribucion(Distribucion, C, J), Jardines),
    length(Jardines, Cantidad).

parejas_en_jardin(Distribucion, A, B, J) :-
    asignacion_distribucion(Distribucion, A, J),
    asignacion_distribucion(Distribucion, B, J),
    A @< B.

asignacion_distribucion(Distribucion, C, J) :-
    member(Elemento, Distribucion),
    nonvar(Elemento),
    Elemento = ubicacion(C, J).

espacio(C, 2) :- criatura(C, _, _, _, grande, _), !.
espacio(C, 1) :- criatura(C, _, _, _, Tamano, _), memberchk(Tamano, [pequena, mediana]).

validar_desafio(Id, Distribucion, Errores) :-
    (   desafio(Id, _)
    ->  validar_distribucion(Distribucion, completa, ErroresBase),
        findall(requisito_desafio_pendiente(Id, Requisito),
                (requisito_desafio(Id, Requisito), \+ requisito_cumplido(Requisito, Distribucion)),
                ErroresDesafio),
        append(ErroresBase, ErroresDesafio, Todos),
        sort(Todos, Errores)
    ;   Errores = [desafio_desconocido(Id)]
    ).

requisito_cumplido(Requisito, Distribucion) :-
    is_list(Distribucion),
    memberchk(Requisito, Distribucion).

descripcion_error(criatura_desconocida(C), Texto) :-
    format(string(Texto), 'La criatura ~w no existe.', [C]).
descripcion_error(jardin_desconocido(J), Texto) :-
    format(string(Texto), 'El jardin ~w no existe.', [J]).
descripcion_error(habitat_incompatible(C, J, H, _), Texto) :-
    format(string(Texto), '~w necesita el habitat ~w, que no ofrece ~w.', [C, H, J]).
descripcion_error(alimento_no_disponible(C, J, A), Texto) :-
    format(string(Texto), '~w necesita ~w y no esta disponible en ~w.', [C, A, J]).
descripcion_error(necesita_refugio(C, J), Texto) :-
    format(string(Texto), '~w es nocturna y ~w no tiene refugio.', [C, J]).
descripcion_error(necesita_iluminacion(C, J), Texto) :-
    format(string(Texto), '~w es diurna y ~w no tiene iluminacion.', [C, J]).
descripcion_error(criatura_repetida(C, N), Texto) :-
    format(string(Texto), '~w aparece ~w veces; debe aparecer una sola vez.', [C, N]).
descripcion_error(criatura_ausente(C), Texto) :-
    format(string(Texto), 'Falta asignar a ~w.', [C]).
descripcion_error(convivencia_incompatible(A, B, J), Texto) :-
    format(string(Texto), '~w y ~w son incompatibles y comparten ~w.', [A, B, J]).
descripcion_error(territoriales_comparten_jardin(A, B, J), Texto) :-
    format(string(Texto), '~w y ~w son territoriales y comparten ~w.', [A, B, J]).
descripcion_error(capacidad_excedida(J, U, C), Texto) :-
    format(string(Texto), '~w requiere ~w unidades, pero su capacidad es ~w.', [J, U, C]).
descripcion_error(asignacion_invalida(X), Texto) :-
    format(string(Texto), 'La asignacion ~w no tiene la forma ubicacion(criatura, jardin).', [X]).
descripcion_error(entrada_invalida(_, M), Texto) :-
    format(string(Texto), 'La distribucion debe ser una lista y el modo debe ser parcial o completa; modo recibido: ~w.', [M]).
descripcion_error(requisito_desafio_pendiente(_, ubicacion(C, J)), Texto) :-
    format(string(Texto), 'El desafio requiere ubicar a ~w en ~w.', [C, J]).
descripcion_error(desafio_desconocido(Id), Texto) :-
    format(string(Texto), 'El desafio ~w no existe.', [Id]).
