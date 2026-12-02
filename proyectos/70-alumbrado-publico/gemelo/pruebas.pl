% Pruebas de la situación 1. Se corren con:
%   swipl -g run_tests -t halt pruebas.pl
% Al principio TODAS deben fallar (todavía no hay reglas): esa es la fase «roja».

:- use_module(library(plunit)).
:- consult(zona_s1).
:- use_module(reglas).

:- begin_tests(situacion1).

% R1: la referencia «pollos» deja una sola candidata y el sensor dice sin corriente.
test(referencia_unica, V == asignado(l1)) :-
    veredicto(r1, V).

test(evidencia_a_favor_de_l1) :-
    explicacion(r1, E),
    memberchk(sin_corriente(l1), E).

% R2: mismo lugar, tres horas después, sin reparación en medio: misma falla.
test(misma_falla_si_sigue_abierta) :-
    misma_falla(r1, r2).

% Si una cuadrilla la reparó entre los dos reportes, ya no es la misma falla.
test(reparacion_en_medio_los_separa,
     [ setup(assertz(user:evento(l1, reparada(cuadrilla1), 12))),
       cleanup(retractall(user:evento(_, _, _))),
       fail ]) :-
    misma_falla(r1, r2).

% R3: «junto al puente»: no hay ninguna luminaria con esa referencia.
test(referencia_sin_luminaria, V == sin_candidata) :-
    veredicto(r3, V).

% R4: «esquina Cedros» deja l3 y l4; l4 tiene corriente, se descarta por telemetría.
test(poda_por_telemetria, V == asignado(l3)) :-
    veredicto(r4, V).

test(evidencia_de_r4) :-
    explicacion(r4, E),
    memberchk(descartada(l4, con_corriente), E),
    memberchk(sin_sensor(l3), E).      % l3 queda asignada pero no confirmada

% R5: solo la calle. Los sensores descartan l2 y l4; quedan l1 y l3.
test(solo_la_calle_es_ambiguo, V == ambiguo([l1, l3])) :-
    veredicto(r5, V).

% Evidencia débil: no se fusiona con nadie.
test(evidencia_debil_no_se_fusiona, [fail]) :-
    misma_falla(r5, r1).

% R6: «junto a la primaria» deja l2, pero el sensor dice que tiene corriente.
test(no_corroborado, V == no_corroborado([l2])) :-
    veredicto(r6, V).

% Distinta luminaria: r4 apunta a l3 y r1 a l1.
test(distinta_luminaria_no_es_misma_falla, [fail]) :-
    misma_falla(r4, r1).

% r3 no tiene candidata, así que no puede ser la misma falla que r1.
test(sin_candidata_no_es_misma_falla, [fail]) :-
    misma_falla(r1, r3).

:- end_tests(situacion1).
