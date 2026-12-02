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
:- use_module(texto).

:- dynamic main_ejecutado/0.
:- dynamic zona_actual/1.
:- dynamic puerto_actual/1.

:- http_handler(root(api/salud), api_salud, []).
:- http_handler(root(api/mapa), api_mapa, []).
:- http_handler(root(api/s4/decision), api_s4_decision, []).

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

% api_s4_decision(+Request)
% Decisión de la situación 4. Acepta ?ahora=N igual que /api/salud y /api/mapa.
api_s4_decision(Request) :-
    preparar_ahora(Request, Preparacion),
    responder_decision(Preparacion, decision_s4_dict).

% responder_decision(+Preparacion, :Constructor)
% Un error de ?ahora responde 400; si no, se arma el diccionario dentro del mutex.
responder_decision(error(Mensaje), _Constructor) :-
    responder_error(400, Mensaje).
responder_decision(sin_ahora, Constructor) :-
    responder_construido(sin_ahora, Constructor).
responder_decision(con_ahora(N), Constructor) :-
    responder_construido(con_ahora(N), Constructor).

responder_construido(Preparacion, Constructor) :-
    ejecutar_gemelo(Preparacion, call(Constructor, Dict)),
    responder_json(Dict).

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

% --- Situación 4 a JSON ---------------------------------------------------------
% Solo serializa: cada número, regla y frase viene de reglas.pl o de texto.pl.

decision_s4_dict(Dict) :-
    zona_actual(Zona),
    reglas:ahora_actual(Ahora),
    reglas:explicacion_decision(
        explicacion(Regla, Meta, comparacion(Ganador, Segundo), Indicios)),
    Ganador = grupo(Atendido, Calle, _Peso, _Antiguedad, _Margen, _Vencida, _Tramo),
    reglas:orden_atencion(Orden),
    findall(pospuesto(Grupo, SiEspera, Cambios),
            reglas:pospuesto(Grupo, SiEspera, Cambios),
            Pospuestos),
    atender_dict(Atendido, Calle, Regla, AtenderJson),
    findall(Posicion-Grupo, nth1(Posicion, Orden, Grupo), Posiciones),
    maplist(orden_dict, Posiciones, OrdenJson),
    maplist(pospuesto_dict, Pospuestos, PospuestosJson),
    campos_dict([atender-AtenderJson, orden-OrdenJson, pospuestos-PospuestosJson],
                DecisionJson),
    explicacion_s4_dict(Regla, Meta, Ganador, Segundo, Indicios, ExplicacionJson),
    texto_s4_dict(Atendido, Calle, Regla, Pospuestos, TextoJson),
    resaltado_s4(Atendido, Pospuestos, ResaltadoJson),
    maplist(grupo_grafica_dict, Orden, GruposJson),
    campos_dict([meta_horas-Meta, grupos-GruposJson], GraficaJson),
    campos_dict([ zona-Zona,
                  ahora-Ahora,
                  decision-DecisionJson,
                  explicacion-ExplicacionJson,
                  texto-TextoJson,
                  resaltado-ResaltadoJson,
                  datos_grafica-GraficaJson
                ], Dict).

atender_dict(Grupo, Calle, Regla, Dict) :-
    Grupo = [Primera|_Resto],
    campos_dict([grupo-Grupo, calle-Calle, luminaria-Primera, regla-Regla], Dict).

% detalle_campos(+Detalle, -Pares): grupo/7 de detalle_grupo/2 a campos con nombre.
detalle_campos(grupo(Grupo, Calle, Peso, Antiguedad, Margen, Vencida, Tramo),
               [ grupo-Grupo, calle-Calle, peso-Peso, antiguedad-Antiguedad,
                 margen-Margen, vencida-Vencida, tramo_oscuro-Tramo ]).

orden_dict(Posicion-Grupo, Dict) :-
    reglas:detalle_grupo(Grupo, Detalle),
    detalle_campos(Detalle, Campos),
    campos_dict([posicion-Posicion|Campos], Dict).

grupo_grafica_dict(Grupo, Dict) :-
    reglas:detalle_grupo(Grupo, Detalle),
    detalle_campos(Detalle, Campos),
    campos_dict(Campos, Dict).

% detalle_json(+Detalle, -Json): none se queda en none (campos_dict lo vuelve null).
detalle_json(none, none).
detalle_json(grupo(Grupo, Calle, Peso, Antiguedad, Margen, Vencida, Tramo), Dict) :-
    detalle_campos(grupo(Grupo, Calle, Peso, Antiguedad, Margen, Vencida, Tramo),
                   Campos),
    campos_dict(Campos, Dict).

pospuesto_dict(pospuesto(Grupo, SiEspera, Cambios), Dict) :-
    reglas:calle_grupo(Grupo, Calle),
    si_espera_dict(SiEspera, SiEsperaJson),
    maplist(cambio_dict, Cambios, CambiosJson),
    campos_dict([ grupo-Grupo, calle-Calle,
                  si_espera-SiEsperaJson, que_cambiaria-CambiosJson ], Dict).

% si_espera_dict(+SiEspera, -Dict): cumple_meta(H) / incumple_meta(H) -> {tipo,horas}.
si_espera_dict(SiEspera, Dict) :-
    SiEspera =.. [Tipo, Horas],
    campos_dict([tipo-Tipo, horas-Horas], Dict).

% cambio_dict(+Cambio, -Dict): capacidad_extra(1), peso_mayor_que(6)... -> {tipo,valor}.
cambio_dict(Cambio, Dict) :-
    Cambio =.. [Tipo, Valor],
    campos_dict([tipo-Tipo, valor-Valor], Dict).

explicacion_s4_dict(Regla, Meta, Ganador, Segundo, Indicios, Dict) :-
    detalle_json(Ganador, GanadorJson),
    detalle_json(Segundo, SegundoJson),
    campos_dict([ganador-GanadorJson, segundo-SegundoJson], ComparacionJson),
    maplist(indicio_dict, Indicios, IndiciosJson),
    campos_dict([ regla-Regla, meta_horas-Meta,
                  comparacion-ComparacionJson, indicios-IndiciosJson ], Dict).

indicio_dict(indicio(tramo_oscuro, Grupo), Dict) :-
    reglas:calle_grupo(Grupo, Calle),
    campos_dict([tipo-tramo_oscuro, grupo-Grupo, calle-Calle], Dict).
indicio_dict(indicio(sitio, Luminaria, Sitio), Dict) :-
    reglas:calle_grupo([Luminaria], Calle),
    campos_dict([tipo-sitio, luminaria-Luminaria, sitio-Sitio, calle-Calle], Dict).

texto_s4_dict(Atendido, Calle, Regla, Pospuestos, Dict) :-
    en_espanol(atender(Atendido, Calle, Regla), Resumen),
    maplist(frase_pospuesto, Pospuestos, Detalle),
    campos_dict([resumen-Resumen, detalle-Detalle], Dict).

frase_pospuesto(pospuesto(Grupo, SiEspera, Cambios), Frase) :-
    reglas:calle_grupo(Grupo, Calle),
    en_espanol(pospuesto(Grupo, Calle, SiEspera, Cambios), Frase).

% resaltado_s4(+Atendido, +Pospuestos, -Lista): {luminaria, rol} por luminaria.
resaltado_s4(Atendido, Pospuestos, Lista) :-
    findall(Luminaria-atendida, member(Luminaria, Atendido), DeAtendido),
    maplist(grupo_pospuesto, Pospuestos, Grupos),
    findall(Luminaria-pospuesta,
            ( member(Grupo, Grupos),
              member(Luminaria, Grupo)
            ),
            DePospuestos),
    append(DeAtendido, DePospuestos, Pares),
    maplist(resaltado_dict, Pares, Lista).

grupo_pospuesto(pospuesto(Grupo, _SiEspera, _Cambios), Grupo).

resaltado_dict(Luminaria-Rol, Dict) :-
    campos_dict([luminaria-Luminaria, rol-Rol], Dict).

% --- Diccionarios con campos con nombre ---------------------------------------

% campos_dict(+Pares, -Dict)
% Arma un diccionario JSON a partir de pares Campo-Valor. Valores: none -> null,
% true/false -> booleanos, otros átomos -> cadenas, números, cadenas y dicts tal
% cual, listas elemento a elemento. Un compuesto es error: nunca se convierte un
% término Prolog en cadena; quien llama debe darle campos con nombre.
campos_dict(Pares, Dict) :-
    maplist(par_json, Pares, ParesJson),
    dict_create(Dict, _Etiqueta, ParesJson).

par_json(Campo-Valor, Campo-Json) :-
    valor_json(Valor, Json).

% valor_json(+Valor, -Json): las clases son excluyentes y findall/3 deja una sola.
valor_json(Valor, Json) :-
    findall(Clase, clase_valor(Valor, Clase), [Clase]),
    convertir_valor(Clase, Valor, Json).

clase_valor(Valor, nulo) :-
    Valor == none.
clase_valor(Valor, booleano) :-
    atom(Valor),
    memberchk(Valor, [true, false]).
clase_valor(Valor, atomo) :-
    atom(Valor),
    \+ memberchk(Valor, [none, true, false]).
clase_valor(Valor, cadena) :-
    string(Valor).
clase_valor(Valor, numero) :-
    number(Valor).
clase_valor(Valor, dict) :-
    is_dict(Valor).
clase_valor(Valor, lista) :-
    is_list(Valor).
clase_valor(Valor, otro) :-
    \+ atomic(Valor),
    \+ is_dict(Valor),
    \+ is_list(Valor).

convertir_valor(nulo, _Valor, null).
convertir_valor(booleano, Valor, Valor).
convertir_valor(atomo, Valor, Json) :-
    atom_string(Valor, Json).
convertir_valor(cadena, Valor, Valor).
convertir_valor(numero, Valor, Valor).
convertir_valor(dict, Valor, Valor).
convertir_valor(lista, Valor, Json) :-
    maplist(valor_json, Valor, Json).
convertir_valor(otro, Valor, _Json) :-
    throw(error(domain_error(valor_json, Valor), campos_dict/2)).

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
