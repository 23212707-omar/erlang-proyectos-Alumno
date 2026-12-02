% Pruebas del servidor, pasos 1 y 2: conversor JSON y carga sin arranque automático.
% Se corren con:
%   swipl -g run_tests -t halt pruebas_servidor.pl

:- use_module(library(plunit)).
:- use_module(library(http/json)).
:- use_module(library(http/http_open)).
:- use_module(servidor).

:- begin_tests(json).

test(atom, J = "hola") :-
    a_json(hola, J).

test(numero_entero, J = 42) :-
    a_json(42, J).

test(numero_flotante, J = 3.5) :-
    a_json(3.5, J).

test(cadena, J = "cadena") :-
    a_json("cadena", J).

test(lista, J = [1,"dos",[3]]) :-
    a_json([1,dos,[3]], J).

test(compuesto, J = _{tipo:f,args:["a",1]}) :-
    a_json(f(a,1), J).

test(anidado,
     J = _{tipo:f,args:[_{tipo:g,args:[_{tipo:h,args:[1]}]}]}) :-
    a_json(f(g(h(1))), J).

test(variable_sin_ligar, J == null) :-
    a_json(_, J).

test(variable_dentro_de_lista, J = [1,null]) :-
    a_json([1,_], J).

test(compuesto_con_variable, J = _{tipo:f,args:[null,2]}) :-
    a_json(f(_,2), J).

:- end_tests(json).

:- begin_tests(carga).

% Cargar el módulo con use_module/1 no debe ejecutar main/0 ni detener el proceso.
test(no_ejecuta_main_al_cargar, true((\+ servidor:main_ejecutado))) :-
    current_predicate(servidor:a_json/2).

:- end_tests(carga).

con_servidor(Goal) :-
    setup_call_cleanup(servidor:iniciar('zona_s4.pl', 18083),
                       Goal,
                       servidor:detener).

pedir(Ruta, CodigoEsperado, Tipo, CORS, Dict) :-
    format(atom(URL), 'http://localhost:18083~w', [Ruta]),
    http_open(URL, Stream,
              [ status_code(Codigo),
                header(content_type, Tipo),
                header(access_control_allow_origin, CORS)
              ]),
    setup_call_cleanup(true, json_read_dict(Stream, Dict), close(Stream)),
    Codigo == CodigoEsperado.

:- begin_tests(api).

test(salud) :-
    con_servidor(
        ( pedir('/api/salud', 200, Tipo, CORS, Dict),
          Tipo == 'application/json',
          CORS == '*',
          get_dict(zona, Dict, "zona_s4.pl"),
          get_dict(ahora, Dict, 100)
        )).

test(mapa) :-
    con_servidor(
        ( pedir('/api/mapa', 200, Tipo, CORS, Dict),
          Tipo == 'application/json',
          CORS == '*',
          get_dict(ahora, Dict, 100),
          get_dict(calles, Dict, [Primera|_]),
          get_dict(nombre, Primera, "cedros"),
          get_dict(orden, Primera, "contiguidad"),
          get_dict(luminarias, Primera, [L89|_]),
          get_dict(id, L89, "l89"),
          get_dict(altura, L89, null),
          get_dict(sitios, L89, []),
          get_dict(referencias, L89, []),
          get_dict(estado, L89, "encendida")
        )).

test(ahora_temporal_y_restauracion) :-
    con_servidor(
        ( pedir('/api/salud?ahora=7', 200, _, _, ConAhora),
          get_dict(ahora, ConAhora, 7),
          pedir('/api/salud', 200, _, _, SinAhora),
          get_dict(ahora, SinAhora, 100)
        )).

test(restaura_con_excepcion) :-
    con_servidor(
        ( catch(servidor:con_ahora(7, throw(boom)), boom, true),
          user:ahora(100)
        )).

test(ahora_invalido) :-
    con_servidor(
        ( pedir('/api/salud?ahora=abc', 400, Tipo, CORS, Dict),
          Tipo == 'application/json',
          CORS == '*',
          get_dict(error, Dict, Error),
          Error \== ""
        )).

:- end_tests(api).
