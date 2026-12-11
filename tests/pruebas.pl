:- begin_tests(jardin_criaturas).

:- use_module('../src/datos').
:- use_module('../src/reglas').
:- use_module('../src/solucionador').

distribucion_valida(D) :-
    solucionador:solucion(D).

test(catalogo_completo) :-
    findall(C, datos:criatura(C, _, _, _, _, _), Criaturas),
    length(Criaturas, 8),
    findall(J, datos:jardin(J, _, _, _, _, _), Jardines),
    length(Jardines, 4).

test(ubicacion_adecuada) :-
    validar_ubicacion(gecko, terrario_rocoso, []).

test(nocturna_sin_refugio) :-
    validar_ubicacion(ajolote, laguna, Errores),
    assertion(Errores == [necesita_refugio(ajolote, laguna)]).

test(diurna_sin_iluminacion_y_habitat) :-
    validar_ubicacion(garza, terrario_rocoso, Errores),
    assertion(member(habitat_incompatible(garza, terrario_rocoso, agua, [roca]), Errores)),
    assertion(member(necesita_iluminacion(garza, terrario_rocoso), Errores)).

test(dieta_sin_recurso) :-
    validar_ubicacion(zorro, terrario_rocoso, Errores),
    assertion(member(alimento_no_disponible(zorro, terrario_rocoso, fruta), Errores)).

test(criatura_y_jardin_desconocidos) :-
    validar_ubicacion(fenix, volcan, Errores),
    assertion(Errores == [criatura_desconocida(fenix), jardin_desconocido(volcan)]).

test(parcial_no_reporta_ausentes) :-
    validar_distribucion([ubicacion(garza, laguna)], parcial, Errores),
    assertion(Errores == []),
    assertion(\+ member(criatura_ausente(_), Errores)).

test(completa_reporta_todas_las_ausentes) :-
    validar_distribucion([], completa, Errores),
    findall(C, member(criatura_ausente(C), Errores), Ausentes),
    assertion(length(Ausentes, 8)).

test(recolecta_incompatibilidad_capacidad_y_duplicado) :-
    Distribucion = [ubicacion(ajolote, laguna), ubicacion(garza, laguna),
                    ubicacion(garza, laguna)],
    validar_distribucion(Distribucion, parcial, Errores),
    assertion(member(necesita_refugio(ajolote, laguna), Errores)),
    assertion(member(convivencia_incompatible(ajolote, garza, laguna), Errores)),
    assertion(member(criatura_repetida(garza, 2), Errores)),
    assertion(member(capacidad_excedida(laguna, 5, 4), Errores)).

test(restriccion_territorial) :-
    validar_distribucion([ubicacion(zorro, bosque), ubicacion(erizo, bosque)], parcial, Errores),
    assertion(member(territoriales_comparten_jardin(erizo, zorro, bosque), Errores)).

test(solucion_completa_valida) :-
    once(distribucion_valida(D)),
    length(D, 8),
    validar_distribucion(D, completa, []).

test(soluciones_canonicas_sin_duplicados) :-
    soluciones(Distribuciones),
    assertion(Distribuciones \= []),
    sort(Distribuciones, SinDuplicados),
    assertion(Distribuciones == SinDuplicados),
    forall(member(D, Distribuciones), orden_canonico(D)).

test(desafio_superado_con_solucion) :-
    once(distribucion_valida(D)),
    once(select(ubicacion(garza, _), D, Resto)),
    append(Resto, [ubicacion(garza, laguna)], Desafio),
    validar_desafio(primera_visita, Desafio, []).

test(desafio_exige_distribucion_completa) :-
    validar_desafio(primera_visita, [ubicacion(garza, laguna)], Errores),
    assertion(member(criatura_ausente(ajolote), Errores)),
    assertion(\+ (Errores = [])).

test(desafio_maneja_entrada_malformada) :-
    validar_desafio(primera_visita, entrada, Errores),
    assertion(member(entrada_invalida(entrada, completa), Errores)),
    assertion(member(requisito_desafio_pendiente(primera_visita, ubicacion(garza, laguna)), Errores)).

orden_canonico(Distribucion) :-
    datos:orden_criaturas(Orden),
    findall(C, member(ubicacion(C, _), Distribucion), Criaturas),
    assertion(Criaturas == Orden).

:- end_tests(jardin_criaturas).
