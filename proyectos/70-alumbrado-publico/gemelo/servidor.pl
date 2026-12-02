% Servidor web del gemelo. Carga una zona, consulta reglas.pl y serializa a JSON.
% No contiene reglas de decisión: el estado, el orden y el mapa vienen de reglas.pl.

:- module(servidor, [a_json/2, iniciar/2, detener/0]).

:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(http/http_server)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_cors)).
:- use_module(library(main)).
:- use_module(reglas).

:- dynamic main_ejecutado/0.
:- dynamic zona_actual/1.
:- dynamic puerto_actual/1.

:- http_handler(root(api/salud), api_salud, []).
:- http_handler(root(api/mapa), api_mapa, []).

% a_json(+Termino, -Json)
% Conversión general a diccionarios JSON. Variables -> null, números -> números,
% listas -> arreglos, átomos y cadenas -> cadenas, compuestos -> _{tipo,args}.
a_json(Termino, Json) :-
    (   var(Termino)
    ->  Json = null
    ;   number(Termino)
    ->  Json = Termino
    ;   is_list(Termino)
    ->  a_json_lista(Termino, Json)
    ;   string(Termino)
    ->  Json = Termino
    ;   atom(Termino)
    ->  atom_string(Termino, Json)
    ;   compound(Termino)
    ->  a_json_compuesto(Termino, Json)
    ;   throw(error(domain_error(json_term, Termino), a_json/2))
    ).

a_json_lista([], []).
a_json_lista([Cabeza|Resto], [JsonCabeza|JsonResto]) :-
    a_json(Cabeza, JsonCabeza),
    a_json_lista(Resto, JsonResto).

a_json_compuesto(Termino, Json) :-
    Termino =.. [Functor|Args],
    maplist(a_json, Args, JsonArgs),
    dict_create(Json, _, [tipo=Functor, args=JsonArgs]).

% iniciar(+Zona, +Puerto)
% Carga la zona en user, deja registrada la zona activa y arranca el servidor.
iniciar(Zona0, Puerto) :-
    texto(Zona0, Zona),
    atom_string(ZonaAtom, Zona),
    set_setting(http:cors, [*]),
    load_files(user:ZonaAtom, []),
    retractall(zona_actual(_)),
    assertz(zona_actual(Zona)),
    retractall(puerto_actual(_)),
    assertz(puerto_actual(Puerto)),
    http_server(http_dispatch, [port(Puerto)]).

% detener/0
% Detiene el servidor del puerto activo y olvida la zona.
detener :-
    (   retract(puerto_actual(Puerto))
    ->  catch(http_stop_server(Puerto, []), _, true)
    ;   true
    ),
    retractall(zona_actual(_)).

% main(+Argv)
% Arranque: swipl servidor.pl -- zona_s4.pl 8084. Tras http_server, el hilo
% principal queda bloqueado para que el proceso no termine.
main(Argv) :-
    assertz(main_ejecutado),
    argv_options(Argv, Posicionales, _Opciones),
    (   Posicionales = [Zona, PuertoTexto0],
        texto(PuertoTexto0, PuertoTexto),
        atom_number(PuertoTexto, Puerto),
        integer(Puerto)
    ->  catch(iniciar(Zona, Puerto), Error,
              ( print_message(error, Error),
                halt(1)
              )),
        texto(Zona, ZonaTexto),
        format(user_error,
               'Gemelo ~w escuchando en http://localhost:~w/api/~n',
               [ZonaTexto, Puerto]),
        thread_get_message(_)
    ;   format(user_error, 'Uso: swipl servidor.pl -- ZONA PUERTO~n', []),
        halt(2)
    ).

% La inicialización normal solo se dispara cuando hay argumentos de línea de
% órdenes. Así, cargar servidor.pl desde las pruebas no arranca ni hace halt.
inicio_si_hay_argumentos :-
    current_prolog_flag(argv, Argv),
    (   Argv == []
    ->  true
    ;   main
    ).

:- initialization(inicio_si_hay_argumentos, after_load).

% --- Endpoints -----------------------------------------------------------------

api_salud(Request) :-
    preparar_ahora(Request, Preparacion),
    (   Preparacion = error(Mensaje)
    ->  responder_error(400, Mensaje)
    ;   ejecutar_gemelo(Preparacion,
            ( zona_actual(Zona),
              reglas:ahora_actual(Ahora),
              Dict = _{zona: Zona, ahora: Ahora}
            )),
        responder_json(Dict)
    ).

api_mapa(Request) :-
    preparar_ahora(Request, Preparacion),
    (   Preparacion = error(Mensaje)
    ->  responder_error(400, Mensaje)
    ;   ejecutar_gemelo(Preparacion, mapa_dict(Dict)),
        responder_json(Dict)
    ).

% ejecutar_gemelo(+Preparacion, :Goal)
% Todas las consultas al gemelo pasan por el mismo mutex. Si hay ?ahora=N, se
% instala temporalmente y se restaura siempre con setup_call_cleanup/3.
ejecutar_gemelo(con_ahora(N), Goal) :-
    con_ahora(N, Goal).
ejecutar_gemelo(sin_ahora, Goal) :-
    with_mutex(gemelo_mutex, Goal).

con_ahora(N, Goal) :-
    with_mutex(gemelo_mutex,
        (   guardar_ahora(Antes),
            retractall(user:ahora(_)),
            assertz(user:ahora(N)),
            setup_call_cleanup(true, Goal, restaurar_ahora(Antes))
        )).

guardar_ahora(Antes) :-
    findall(Ahora, user:ahora(Ahora), Antes).

restaurar_ahora(Antes) :-
    retractall(user:ahora(_)),
    forall(member(Ahora, Antes), assertz(user:ahora(Ahora))).

preparar_ahora(Request, Preparacion) :-
    (   parametro_ahora(Request, Valor)
    ->  (   texto(Valor, Texto),
            atom_number(Texto, Numero),
            integer(Numero)
        ->  Preparacion = con_ahora(Numero)
        ;   Preparacion = error("El parametro ahora debe ser un entero")
        )
    ;   Preparacion = sin_ahora
    ).

parametro_ahora(Request, Valor) :-
    memberchk(search(Query), Request),
    member(ahora=Valor, Query).

% --- Mapa a JSON ---------------------------------------------------------------

mapa_dict(Dict) :-
    reglas:ahora_actual(Ahora),
    reglas:mapa(Calles),
    maplist(calle_dict, Calles, CallesJson),
    Dict = _{ahora: Ahora, calles: CallesJson}.

calle_dict(calle(Nombre, Orden, Luminarias), Dict) :-
    texto(Nombre, NombreTexto),
    texto(Orden, OrdenTexto),
    maplist(luminaria_dict, Luminarias, LuminariasJson),
    Dict = _{nombre: NombreTexto,
             orden: OrdenTexto,
             luminarias: LuminariasJson}.

luminaria_dict(mapa_luminaria(Id, Calle, Circuito, Tablero, Altura,
                              Sitios, Referencias, Estado), Dict) :-
    texto(Id, IdTexto),
    texto(Calle, CalleTexto),
    texto(Circuito, CircuitoTexto),
    texto(Tablero, TableroTexto),
    altura_json(Altura, AlturaJson),
    maplist(texto, Sitios, SitiosJson),
    maplist(texto, Referencias, ReferenciasJson),
    texto(Estado, EstadoTexto),
    Dict = _{id: IdTexto,
             calle: CalleTexto,
             circuito: CircuitoTexto,
             tablero: TableroTexto,
             altura: AlturaJson,
             sitios: SitiosJson,
             referencias: ReferenciasJson,
             estado: EstadoTexto}.

altura_json(Altura, Json) :-
    (   Altura == none
    ->  Json = null
    ;   Json = Altura
    ).

% --- Respuestas JSON y CORS ----------------------------------------------------

responder_json(Dict) :-
    responder_json(200, Dict).

responder_json(Codigo, Dict) :-
    cors_enable,
    reply_json_dict(Dict,
                    [ status(Codigo),
                      content_type('application/json')
                    ]).

responder_error(Codigo, Mensaje) :-
    responder_json(Codigo, _{error: Mensaje}).

% --- Utilidades ----------------------------------------------------------------

texto(Valor, Texto) :-
    (   atom(Valor)
    ->  atom_string(Valor, Texto)
    ;   string(Valor)
    ->  Texto = Valor
    ;   number(Valor)
    ->  number_string(Valor, Texto)
    ;   Texto = Valor
    ).
