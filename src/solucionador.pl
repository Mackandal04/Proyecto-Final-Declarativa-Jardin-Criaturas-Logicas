:- module(solucionador, [solucion/1, soluciones/1]).

:- use_module(datos).
:- use_module(reglas).

% Genera asignaciones en el orden canonico del catalogo y poda con el validador.
solucion(Distribucion) :-
    orden_criaturas(Criaturas),
    jardines(Jardines),
    generar(Criaturas, Jardines, [], Distribucion),
    validar_distribucion(Distribucion, completa, []).

generar([], _, Acumulada, Acumulada).
generar([Criatura|Resto], Jardines, Acumulada, Distribucion) :-
    member(Jardin, Jardines),
    append(Acumulada, [ubicacion(Criatura, Jardin)], Parcial),
    validar_distribucion(Parcial, parcial, []),
    generar(Resto, Jardines, Parcial, Distribucion).

% Recolecta mediante backtracking todas las distribuciones canonicas validas.
soluciones(Distribuciones) :-
    findall(Distribucion, solucion(Distribucion), Distribuciones).
