:- module(api, [iniciar/0, iniciar_servidor/1, detener_servidor/1]).

:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_files)).
:- use_module(library(http/http_json)).
:- use_module(datos).
:- use_module(reglas).
:- use_module(solucionador).

:- dynamic web_root/1.
:- prolog_load_context(file, ApiFile),
   file_directory_name(ApiFile, SrcDir),
   directory_file_path(SrcDir, '..', ProjectDir),
   absolute_file_name(ProjectDir, AbsoluteProject, [file_type(directory)]),
   directory_file_path(AbsoluteProject, web, WebDir),
   asserta(api:web_root(WebDir)).

:- multifile mime:mime_extension/2.
mime:mime_extension(js, text/javascript).

:- http_handler(root(api/state), estado_handler, [method(get)]).
:- http_handler(root(api/validate/location), ubicacion_handler, [method(post)]).
:- http_handler(root(api/validate/distribution), distribucion_handler, [method(post)]).
:- http_handler(root(api/challenge), desafio_handler, [method(post)]).
:- http_handler(root(api/solution), solucion_handler, [method(get)]).
:- http_handler(root(api/solutions), soluciones_handler, [method(get)]).
:- http_handler(root(.), index_handler, [method(get)]).
:- http_handler(root('styles.css'), styles_handler, [method(get)]).
:- http_handler(root(js/'app.js'), app_script_handler, [method(get)]).
:- http_handler(root(js/'world.js'), world_script_handler, [method(get)]).
:- http_handler(root(assets/'creatures-atlas.png'), sprite_handler, [method(get)]).

% Inicia el frontend y la API en loopback, sin exponer el servidor a la red.
iniciar :-
    iniciar_servidor(8080),
    format('Jardin de Criaturas Logicas disponible en http://127.0.0.1:8080/~n'),
    format('Presiona Ctrl+C para detener el servidor.~n'),
    thread_get_message(_).

iniciar_servidor(Puerto) :-
    http_server(http_dispatch, [port(Puerto), bind('127.0.0.1')]).

detener_servidor(Puerto) :-
    http_stop_server(Puerto, []).

index_handler(Request) :-
    serve_web_file('index.html', text/html, Request).

styles_handler(Request) :-
    serve_web_file('styles.css', text/css, Request).

app_script_handler(Request) :-
    serve_web_file('js/app.js', text/javascript, Request).

world_script_handler(Request) :-
    serve_web_file('js/world.js', text/javascript, Request).

sprite_handler(Request) :-
    serve_web_file('assets/creatures-atlas.png', image/png, Request).

serve_web_file(RelativePath, MimeType, Request) :-
    web_root(Root),
    directory_file_path(Root, RelativePath, File),
    http_reply_file(File, [mime_type(MimeType), unsafe(true)], Request).

estado_handler(_Request) :-
    orden_criaturas(Orden),
    maplist(criatura_json, Orden, Criaturas),
    jardines(OrdenJardines),
    maplist(jardin_json, OrdenJardines, Jardines),
    findall(_{id:Numero, description:Descripcion}, regla(Numero, Descripcion), Reglas),
    findall(_{id:Id, description:Descripcion}, desafio(Id, Descripcion), Desafios),
    reply_json_dict(_{creatures:Criaturas, gardens:Jardines, rules:Reglas, challenges:Desafios}).

criatura_json(Id, _{id:Id, habitat:Habitat, diet:Dieta, food:Alimento,
                    activity:Actividad, size:Tamano, temperament:Temperamento}) :-
    criatura(Id, Habitat, Dieta, Actividad, Tamano, Temperamento),
    alimento_requerido(Id, Alimento).

jardin_json(Id, _{id:Id, habitats:Habitats, foods:Alimentos,
                  lighting:Iluminacion, shelter:Refugio, capacity:Capacidad}) :-
    jardin(Id, Habitats, Alimentos, Iluminacion, Refugio, Capacidad).

ubicacion_handler(Request) :-
    manejar_json(Request, ubicacion_request).

ubicacion_request(Body) :-
    texto_requerido(Body, creature, Criatura),
    texto_requerido(Body, garden, Jardin),
    validar_ubicacion(Criatura, Jardin, Errores),
    respuesta_validacion(Errores, Respuesta),
    reply_json_dict(Respuesta).

distribucion_handler(Request) :-
    manejar_json(Request, distribucion_request).

distribucion_request(Body) :-
    texto_requerido(Body, mode, Modo),
    asignaciones_requeridas(Body, Distribucion),
    validar_distribucion(Distribucion, Modo, Errores),
    respuesta_validacion(Errores, Respuesta),
    reply_json_dict(Respuesta).

desafio_handler(Request) :-
    manejar_json(Request, desafio_request).

desafio_request(Body) :-
    texto_requerido(Body, challenge, Id),
    asignaciones_requeridas(Body, Distribucion),
    validar_desafio(Id, Distribucion, Errores),
    respuesta_validacion(Errores, Respuesta),
    reply_json_dict(Respuesta).

% Los errores de transporte o estructura se expresan como JSON comprensible.
manejar_json(Request, Predicado) :-
    catch((http_read_json_dict(Request, Body), call(Predicado, Body)),
          _,
          reply_json_dict(_{error:"Solicitud no valida. Revisa los campos enviados."},
                          [status(400)])).

texto_requerido(Dict, Clave, Atom) :-
    (   get_dict(Clave, Dict, Valor), string(Valor), normalize_space(string(Texto), Valor), Texto \= ""
    ->  atom_string(Atom, Texto)
    ;   throw(error(api_field_missing(Clave), _))
    ).

asignaciones_requeridas(Dict, Distribucion) :-
    (   get_dict(assignments, Dict, Filas), is_list(Filas)
    ->  maplist(asignacion_json, Filas, Distribucion)
    ;   throw(error(api_field_missing(assignments), _))
    ).

asignacion_json(Fila, ubicacion(Criatura, Jardin)) :-
    texto_requerido(Fila, creature, Criatura),
    texto_requerido(Fila, garden, Jardin).

respuesta_validacion(Errores, _{valid:Valida, errors:ErroresJson}) :-
    (Errores == [] -> Valida = true ; Valida = false),
    maplist(error_json, Errores, ErroresJson).

error_json(Error, Json) :-
    functor(Error, Nombre, _),
    atom_string(Nombre, Codigo),
    descripcion_error(Error, Mensaje),
    Base = _{code:Codigo, message:Mensaje},
    (   error_garden(Error, Jardin)
    ->  put_dict(garden, Base, Jardin, ConJardin),
        (error_creature(Error, Criatura)
        -> put_dict(creature, ConJardin, Criatura, Json)
        ;  Json = ConJardin)
    ;   Json = _{code:Codigo, message:Mensaje}
    ).

error_garden(habitat_incompatible(_, Jardin, _, _), Jardin).
error_garden(alimento_no_disponible(_, Jardin, _), Jardin).
error_garden(necesita_refugio(_, Jardin), Jardin).
error_garden(necesita_iluminacion(_, Jardin), Jardin).
error_garden(convivencia_incompatible(_, _, Jardin), Jardin).
error_garden(territoriales_comparten_jardin(_, _, Jardin), Jardin).
error_garden(capacidad_excedida(Jardin, _, _), Jardin).
error_garden(jardin_desconocido(Jardin), Jardin).
error_garden(requisito_desafio_pendiente(_, ubicacion(_, Jardin)), Jardin).

error_creature(habitat_incompatible(Criatura, _, _, _), Criatura).
error_creature(alimento_no_disponible(Criatura, _, _), Criatura).
error_creature(necesita_refugio(Criatura, _), Criatura).
error_creature(necesita_iluminacion(Criatura, _), Criatura).
error_creature(requisito_desafio_pendiente(_, ubicacion(Criatura, _)), Criatura).

solucion_handler(_Request) :-
    (   once(solucion(Distribucion))
    ->  distribution_json(Distribucion, Json),
        reply_json_dict(_{found:true, distribution:Json})
    ;   reply_json_dict(_{found:false, distribution:[]})
    ).

soluciones_handler(_Request) :-
    soluciones(Distribuciones),
    maplist(distribution_json, Distribuciones, Json),
    length(Json, Cantidad),
    reply_json_dict(_{count:Cantidad, solutions:Json}).

distribution_json(Distribucion, Json) :-
    maplist(asignacion_salida, Distribucion, Json).

asignacion_salida(ubicacion(Criatura, Jardin), _{creature:Criatura, garden:Jardin}).
