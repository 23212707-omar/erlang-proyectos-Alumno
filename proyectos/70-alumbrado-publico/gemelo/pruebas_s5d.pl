% Pruebas de la situación 5, paso D: a media jornada, una cuadrilla se queda sin camión.
% Escenario aparte (zona_s5b): ya hubo reparaciones, el tablero t33 ya se restableció y
% cuadrilla2 está sin camión. Se corren con:
%   swipl -g run_tests -t halt pruebas_s5d.pl

:- use_module(library(plunit)).
:- consult(zona_s5b).
:- use_module(reglas).

:- begin_tests(situacion5d).

cambiar_ahora(H) :-
    retractall(user:ahora(_)),
    assertz(user:ahora(H)).

% --- El estado a media jornada ----------------------------------------------------------------

test(cuadrilla1_sigue_donde_quedo, L == l301) :-
    inicio_cuadrilla(cuadrilla1, L).

% A las 205 pasaron 5 horas (300 min): a cuadrilla1 le quedan 180.
test(capacidad_de_cuadrilla1, M == 180) :-
    capacidad(cuadrilla1, M).

% Sin camión no viaja: no puede tomar más tareas.
test(sin_camion_no_tiene_capacidad, M == 0) :-
    capacidad(cuadrilla2, M).

% Lo ya reparado no está pendiente (l309, l301 y l302 ya tienen corriente) y el tablero ya
% se restableció: ya no hace falta su tarea ni hay dependencia.
test(fresnos_ya_no_requiere_tablero, [fail]) :-
    requiere_tablero([l320,l321,l322], _).

test(tareas_pendientes,
     Ts == [visita([l314,l315,l316]), visita([l320,l321,l322])]) :-
    tareas_del_dia(Ts).

% --- A las 205 todavía hay plan, y es uno solo: Olmos y luego Fresnos (180 de 180 minutos) -----

test(un_solo_plan_a_las_205,
     Ps == [[ ruta(cuadrilla1, [visita([l314,l315,l316]), visita([l320,l321,l322])]) ]]) :-
    planes(Ps).

% Al revés (Fresnos y luego Olmos) serían 190 minutos: no cabe.
test(resultado_a_las_205,
     R == plan([[ ruta(cuadrilla1, [visita([l314,l315,l316]), visita([l320,l321,l322])]) ]])) :-
    resultado_dia(R).

% --- A las 206 le quedan 120 minutos: ya no caben las dos --------------------------------------

test(sin_planes_a_las_206,
     [setup(cambiar_ahora(206)), cleanup(cambiar_ahora(205)), true(Ps == [])]) :-
    planes(Ps).

% Se deja fuera la visita que quede más abajo en el orden de atención de la situación 4:
% Fresnos pesa 2 (tramo oscuro y clínica) y Olmos 1 (tramo oscuro), así que Olmos no cabe.
test(parcial_a_las_206,
     [setup(cambiar_ahora(206)), cleanup(cambiar_ahora(205)),
      true((P, N) == ([ruta(cuadrilla1, [visita([l320,l321,l322])])],
                      [visita([l314,l315,l316])]))]) :-
    resultado_dia(sin_plan(P, N, _)).

% A las 207 le quedan 60 minutos: ni una sola visita cabe (Olmos 95, Fresnos 105). Las dos
% quedan fuera, en orden de atención: primero Fresnos y luego Olmos.
test(parcial_a_las_207,
     [setup(cambiar_ahora(207)), cleanup(cambiar_ahora(205)),
      true((P, N) == ([ruta(cuadrilla1, [])],
                      [visita([l320,l321,l322]), visita([l314,l315,l316])]))]) :-
    resultado_dia(sin_plan(P, N, _)).

% Una sola respuesta.
test(una_sola_respuesta_a_las_206,
     [setup(cambiar_ahora(206)), cleanup(cambiar_ahora(205)), true(N == 1)]) :-
    findall(R, resultado_dia(R), Rs),
    length(Rs, N).

:- end_tests(situacion5d).
