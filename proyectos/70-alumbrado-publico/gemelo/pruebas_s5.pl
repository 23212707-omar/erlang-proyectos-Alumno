% Pruebas de la situación 5, paso A: costo de una visita, traslados, rutas y capacidad del día.
% Se corren con:
%   swipl -g run_tests -t halt pruebas_s5.pl
% Al principio fallan (fase «roja»); si un predicado no existe, el error cuenta como fallo.

:- use_module(library(plunit)).
:- consult(zona_s5).
:- use_module(reglas).

:- begin_tests(situacion5).

cambiar_ahora(H) :-
    retractall(user:ahora(_)),
    assertz(user:ahora(H)).

% --- Costo de una visita: 25 min por luminaria baja, 40 por luminaria alta (más de 6 m) -------

test(costo_de_dos_bajas, M == 50) :-
    costo_visita([l301,l302], M).

% l309 mide 8 m: necesita canastilla.
test(costo_de_una_alta, M == 40) :-
    costo_visita([l309], M).

test(costo_del_tramo_de_olmos, M == 75) :-
    costo_visita([l314,l315,l316], M).

% --- Traslado: 1 minuto por cada 50 metros, en ambos sentidos ----------------------------------

test(traslado_del_deposito, M == 20) :-
    traslado(deposito, l309, M).

% La distancia se declaró de l301 a l309; el traslado vale al revés también.
test(traslado_simetrico_a, M == 12) :-
    traslado(l301, l309, M).

test(traslado_simetrico_b, M == 12) :-
    traslado(l309, l301, M).

test(sin_traslado_en_el_mismo_lugar, M == 0) :-
    traslado(l320, l320, M).

% --- Tareas: duración y lugar -----------------------------------------------------------------

test(duracion_de_una_visita, M == 40) :-
    duracion_tarea(visita([l309]), M).

test(duracion_de_restablecer_un_tablero, M == 60) :-
    duracion_tarea(tablero(t33), M).

% El lugar de una visita es su primera luminaria (el grupo viene ordenado).
test(lugar_de_una_visita, L == l314) :-
    lugar_tarea(visita([l314,l315,l316]), L).

test(lugar_de_un_tablero, L == l320) :-
    lugar_tarea(tablero(t33), L).

% --- Tiempo de una ruta: traslados + trabajo, sin regreso al depósito -------------------------

test(ruta_de_una_visita, M == 60) :-         % 20 de traslado + 40 de trabajo
    tiempo_ruta(deposito, [visita([l309])], M).

test(ruta_de_dos_visitas, M == 145) :-       % 20+40 + 10+75
    tiempo_ruta(deposito, [visita([l309]), visita([l314,l315,l316])], M).

% El tablero y las luminarias de su circuito quedan en el mismo lugar: no hay traslado entre ellos.
test(ruta_tablero_y_circuito, M == 175) :-   % 40+60 + 0+75
    tiempo_ruta(deposito, [tablero(t33), visita([l320,l321,l322])], M).

test(ruta_vacia, M == 0) :-
    tiempo_ruta(deposito, [], M).

% --- Dónde empieza cada cuadrilla y cuánto tiempo le queda ------------------------------------

test(empieza_en_el_deposito, L == deposito) :-
    inicio_cuadrilla(cuadrilla1, L).

test(jornada_completa, M == 480) :-
    capacidad(cuadrilla1, M).

% A las 202 ya pasaron 2 horas (120 min) de la jornada.
test(capacidad_a_las_202,
     [setup(cambiar_ahora(202)), cleanup(cambiar_ahora(200)), true(M == 360)]) :-
    capacidad(cuadrilla2, M).

:- end_tests(situacion5).
