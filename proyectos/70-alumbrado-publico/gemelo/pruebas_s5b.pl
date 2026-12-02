% Pruebas de la situación 5, paso B: qué visitas no pueden esperar y de qué dependen.
% Se corren con:
%   swipl -g run_tests -t halt pruebas_s5b.pl

:- use_module(library(plunit)).
:- consult(zona_s5).
:- use_module(reglas).

:- begin_tests(situacion5b).

cambiar_ahora(H) :-
    retractall(user:ahora(_)),
    assertz(user:ahora(H)).

% --- Obligatorias hoy: si esperan un día incumplen su meta de 72 h (si_espera, situación 4) ----

% B: lleva 70 h, esperando llegaría a 94 h.
test(obligatoria_la_mas_vieja, [true]) :-
    obligatoria([l309]).

test(obligatoria_olmos, [true]) :-
    obligatoria([l314,l315,l316]).

test(obligatoria_fresnos, [true]) :-
    obligatoria([l320,l321,l322]).

% A (Pinos) lleva 20 h: esperando un día le sobran 28 h.
test(pinos_puede_esperar, [fail]) :-
    obligatoria([l301,l302]).

% Límite: a las 228 Pinos llevaría justo 72 h esperando un día; a las 229 ya no cumple.
test(pinos_a_las_228_todavia_cumple,
     [setup(cambiar_ahora(228)), cleanup(cambiar_ahora(200)), fail]) :-
    obligatoria([l301,l302]).

test(pinos_a_las_229_ya_no_cumple,
     [setup(cambiar_ahora(229)), cleanup(cambiar_ahora(200)), true]) :-
    obligatoria([l301,l302]).

% --- Dependencia: un circuito sin energía no se repara hasta restablecer su tablero ----------

% El circuito c33 (Fresnos) tiene tres sensores sin corriente y ninguno con corriente: su tablero
% t33 está sin energía (situación 2).
test(fresnos_requiere_el_tablero, all(T == [t33])) :-
    requiere_tablero([l320,l321,l322], T).

test(olmos_no_requiere_tablero, [fail]) :-
    requiere_tablero([l314,l315,l316], _).

test(depende_de_la_tarea_del_tablero,
     all(T2 == [tablero(t33)])) :-
    depende(visita([l320,l321,l322]), T2).

test(olmos_no_depende_de_nada, [fail]) :-
    depende(visita([l314,l315,l316]), _).

% --- Las tareas del día: las visitas obligatorias y los tableros que necesitan ----------------

% Pinos (A) puede esperar y no aparece. Sale el tablero t33 porque Fresnos lo necesita.
test(tareas_del_dia,
     Ts == [ tablero(t33),
             visita([l309]),
             visita([l314,l315,l316]),
             visita([l320,l321,l322]) ]) :-
    tareas_del_dia(Ts).

% A las 229 Pinos ya no puede esperar y entra.
test(tareas_a_las_229,
     [setup(cambiar_ahora(229)), cleanup(cambiar_ahora(200)),
      true(Ts == [ tablero(t33),
                   visita([l301,l302]),
                   visita([l309]),
                   visita([l314,l315,l316]),
                   visita([l320,l321,l322]) ])]) :-
    tareas_del_dia(Ts).

:- end_tests(situacion5b).
