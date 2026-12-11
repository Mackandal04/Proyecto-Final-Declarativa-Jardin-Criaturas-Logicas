:- begin_tests(api_jardin).

:- use_module('../src/api').
:- use_module(library(http/http_client)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_open)).
:- use_module(library(readutil)).

servidor_prueba(18881).

iniciar_servidor_prueba :-
    servidor_prueba(Puerto),
    api:iniciar_servidor(Puerto).

detener_servidor_prueba :-
    servidor_prueba(Puerto),
    api:detener_servidor(Puerto).

url_api(Ruta, URL) :-
    servidor_prueba(Puerto),
    format(string(URL), 'http://127.0.0.1:~w~w', [Puerto, Ruta]).

test(estado_expone_catalogos_y_desafio,
     [setup(iniciar_servidor_prueba), cleanup(detener_servidor_prueba)]) :-
    url_api('/api/state', URL),
    http_get(URL, Estado, [json_object(dict)]),
    get_dict(creatures, Estado, Criaturas),
    get_dict(gardens, Estado, Jardines),
    get_dict(challenges, Estado, Desafios),
    assertion(length(Criaturas, 8)),
    assertion(length(Jardines, 4)),
    assertion(Desafios \= []).

test(frontend_modulos_y_sprite_se_sirven,
     [setup(iniciar_servidor_prueba), cleanup(detener_servidor_prueba)]) :-
    url_api('/', URLPagina),
    setup_call_cleanup(http_open(URLPagina, Pagina, []),
                       (read_stream_to_codes(Pagina, CodigoHtml), string_codes(Html, CodigoHtml)),
                       close(Pagina)),
    assertion(sub_string(Html, _, _, _, "<canvas")),
    url_api('/js/app.js', URLModulo),
    setup_call_cleanup(http_open(URLModulo, Modulo, []),
                       (read_stream_to_codes(Modulo, CodigoJs), string_codes(JavaScript, CodigoJs)),
                       close(Modulo)),
    assertion(sub_string(JavaScript, _, _, _, "startGame();")),
    url_api('/assets/creatures-atlas.png', URLSprite),
    setup_call_cleanup(http_open(URLSprite, Sprite, []),
                       (get_byte(Sprite, 137), get_byte(Sprite, 80), get_byte(Sprite, 78), get_byte(Sprite, 71)),
                       close(Sprite)).

test(ubicacion_invalida_vuelve_desde_prolog,
     [setup(iniciar_servidor_prueba), cleanup(detener_servidor_prueba)]) :-
    url_api('/api/validate/location', URL),
    http_post(URL, json(_{creature:"ajolote", garden:"laguna"}), Respuesta,
              [json_object(dict)]),
    get_dict(valid, Respuesta, Valida),
    get_dict(errors, Respuesta, Errores),
    assertion(Valida == false),
    Errores = [Error|_],
    get_dict(code, Error, Codigo),
    assertion(Codigo == "necesita_refugio").

test(distribucion_completa_valida_por_api,
     [setup(iniciar_servidor_prueba), cleanup(detener_servidor_prueba)]) :-
    url_api('/api/validate/distribution', URL),
    once(solucionador:solucion(Distribucion)),
    maplist(asignacion_dict, Distribucion, Asignaciones),
    http_post(URL, json(_{mode:"completa", assignments:Asignaciones}), Respuesta,
              [json_object(dict)]),
    assertion(Respuesta.valid == true),
    assertion(Respuesta.errors == []).

test(desafio_aplica_requisito_del_mundo,
     [setup(iniciar_servidor_prueba), cleanup(detener_servidor_prueba)]) :-
    url_api('/api/challenge', URL),
    once(solucionador:solucion(Distribucion)),
    maplist(asignacion_dict, Distribucion, Asignaciones),
    http_post(URL, json(_{challenge:"primera_visita", assignments:Asignaciones}), Respuesta,
              [json_object(dict)]),
    assertion(Respuesta.valid == true).

test(solucion_se_obtiene_del_solucionador,
     [setup(iniciar_servidor_prueba), cleanup(detener_servidor_prueba)]) :-
    url_api('/api/solution', URL),
    http_get(URL, Respuesta, [json_object(dict)]),
    assertion(Respuesta.found == true),
    length(Respuesta.distribution, 8).

asignacion_dict(ubicacion(Criatura, Jardin), _{creature:Criatura, garden:Jardin}).

:- end_tests(api_jardin).
