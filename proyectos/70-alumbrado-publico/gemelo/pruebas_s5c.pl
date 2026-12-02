% Pruebas de la situación 5, paso C: los planes válidos del día (backtracking sobre reparto y orden).
% Se corren con:
%   swipl -g run_tests -t halt pruebas_s5c.pl

:- use_module(library(plunit)).
:- consult(zona_s5).
:- use_module(reglas).

:- begin_tests(situacion5c).

% Un plan es una lista con una ruta por cuadrilla disponible: [ruta(cuadrilla1, [...]), ...].
% Válido: cubre todas las tareas del día, cada ruta cabe en la capacidad de su cuadrilla y el
% tablero se restablece ANTES de visitar su circuito, en la misma ruta.

% Con todo el día por delante hay 40 maneras: el tablero y Fresnos van juntos (2 cuadrillas),
% Olmos y la visita alta de Cedros se reparten y se ordenan de todas las formas que caben.
test(hay_cuarenta_planes, N == 40) :-
    planes(Ps),
    length(Ps, N).

test(sin_planes_repetidos, N == 40) :-
    planes(Ps),
    sort(Ps, Unicos),
    length(Unicos, N).

% Un plan concreto que sí debe estar: cuadrilla1 restablece el tablero, repara Fresnos y luego
% la visita alta de Cedros; cuadrilla2 hace Olmos.
test(un_plan_valido_esta,
     [true(memberchk(Plan, Ps))]) :-
    Plan = [ ruta(cuadrilla1, [ tablero(t33), visita([l320,l321,l322]), visita([l309]) ]),
             ruta(cuadrilla2, [ visita([l314,l315,l316]) ]) ],
    planes(Ps).

% Uno que no debe estar: visitar Fresnos ANTES de restablecer el tablero.
test(fresnos_antes_del_tablero_no_esta, [fail]) :-
    Plan = [ ruta(cuadrilla1, [ visita([l320,l321,l322]), tablero(t33), visita([l309]) ]),
             ruta(cuadrilla2, [ visita([l314,l315,l316]) ]) ],
    planes(Ps),
    memberchk(Plan, Ps).

% Y otro que tampoco: el tablero en una cuadrilla y Fresnos en la otra (la misma cuadrilla
% restablece el tablero y repara su circuito).
test(tablero_y_fresnos_en_cuadrillas_distintas_no_esta, [fail]) :-
    Plan = [ ruta(cuadrilla1, [ tablero(t33), visita([l309]) ]),
             ruta(cuadrilla2, [ visita([l320,l321,l322]), visita([l314,l315,l316]) ]) ],
    planes(Ps),
    memberchk(Plan, Ps).

% Todos los planes respetan la dependencia y la capacidad.
test(todos_respetan_la_dependencia) :-
    planes(Ps),
    forall(member(P, Ps),
           ( member(ruta(_, Ts), P),
             memberchk(tablero(t33), Ts),
             nth0(I, Ts, tablero(t33)),
             nth0(J, Ts, visita([l320,l321,l322])),
             I < J )).

test(todos_caben_en_la_jornada) :-
    planes(Ps),
    forall(( member(P, Ps), member(ruta(C, Ts), P) ),
           ( inicio_cuadrilla(C, Desde),
             tiempo_ruta(Desde, Ts, Min),
             capacidad(C, Cap),
             Min =< Cap )).

% Cada tarea del día aparece exactamente una vez en cada plan.
test(cada_tarea_una_vez) :-
    tareas_del_dia(Tareas),
    planes(Ps),
    forall(member(P, Ps),
           ( findall(T, (member(ruta(_, Ts), P), member(T, Ts)), Todas),
             msort(Todas, Ordenadas),
             msort(Tareas, Ordenadas) )).

% plan_valido/1 da los planes uno por uno (backtracking) y el primero es de los 40.
test(plan_valido_da_uno_por_vez, [true(memberchk(P, Ps))]) :-
    planes(Ps),
    once(plan_valido(P)).

:- end_tests(situacion5c).
