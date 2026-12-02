% Pruebas de la situación 4, paso D: a quién se le falla y qué tendría que cambiar.
% Se corren con:
%   swipl -g run_tests -t halt pruebas_s4d.pl

:- use_module(library(plunit)).
:- consult(zona_s4).
:- use_module(reglas).

:- begin_tests(situacion4d).

cambiar_ahora(H) :-
    retractall(user:ahora(_)),
    assertz(user:ahora(H)).

% --- ¿Qué pasa si el lugar espera un día? (horas_por_dia = 24, meta = 72 h) -------------------

% El tramo lleva 66 h: esperando un día llegaría a 90 h, 18 h más allá de la meta.
test(tramo_incumple_si_espera, R == incumple_meta(18)) :-
    si_espera([l95,l96,l97], R).

% La clínica lleva 10 h: esperando un día llegaría a 34 h, le sobran 38 h.
test(clinica_cumple_si_espera, R == cumple_meta(38)) :-
    si_espera([l90], R).

test(fresnos_cumple_si_espera, R == cumple_meta(8)) :-
    si_espera([l100,l101], R).

% Límite: a las 118 Pinos lleva 48 h; esperando un día llega justo a 72 h y todavía cumple.
test(justo_cumple_la_meta,
     [setup(cambiar_ahora(118)), cleanup(cambiar_ahora(100)), true(R == cumple_meta(0))]) :-
    si_espera([l110], R).

% A las 119 llevaría 73 h: se pasa una hora.
test(una_hora_de_mas_incumple,
     [setup(cambiar_ahora(119)), cleanup(cambiar_ahora(100)), true(R == incumple_meta(1))]) :-
    si_espera([l110], R).

% A las 133 el tramo lleva 99 h; esperando un día serían 123 h: 51 h de más.
test(ya_vencida_incumple_mas,
     [setup(cambiar_ahora(133)), cleanup(cambiar_ahora(100)), true(R == incumple_meta(51))]) :-
    si_espera([l95,l96,l97], R).

test(clinica_a_las_107,
     [setup(cambiar_ahora(107)), cleanup(cambiar_ahora(100)), true(R == cumple_meta(31))]) :-
    si_espera([l90], R).

% --- Qué tendría que cambiar para atender también a G ----------------------------------------

% La clínica pierde por peso (1 contra 6): con una visita más, o con peso mayor que 6.
test(cambios_si_pierde_por_peso,
     C == [capacidad_extra(1), peso_mayor_que(6)]) :-
    que_cambiaria([l95,l96,l97], [l90], C).

% Con el mismo peso gana la más antigua (Fresnos, 40 h): Pinos tendría que ser más antigua.
test(cambios_si_pierde_por_antiguedad,
     C == [capacidad_extra(1), antiguedad_mayor_que(40)]) :-
    que_cambiaria([l100,l101], [l110], C).

% A las 107 el tramo está vencido y la clínica no: tendría que estar vencida y pesar más.
test(cambios_si_pierde_por_no_estar_vencida,
     [setup(cambiar_ahora(107)), cleanup(cambiar_ahora(100)),
      true(C == [capacidad_extra(1), vencida_y_peso_mayor_que(6)])]) :-
    que_cambiaria([l95,l96,l97], [l90], C).

% Si G le ganaría al supuesto ganador, no tiene sentido preguntar qué cambiar.
test(el_que_gana_no_tiene_cambios, [fail]) :-
    que_cambiaria([l90], [l95,l96,l97], _).

% --- A quién se le falla: todos los lugares que no son el ganador, en orden de atención -------

test(pospuestos_a_las_100,
     Ps == [ pospuesto([l90],       cumple_meta(38), [capacidad_extra(1), peso_mayor_que(6)]),
             pospuesto([l100,l101], cumple_meta(8),  [capacidad_extra(1), peso_mayor_que(6)]),
             pospuesto([l110],      cumple_meta(18), [capacidad_extra(1), peso_mayor_que(6)]) ]) :-
    findall(pospuesto(G, S, C), pospuesto(G, S, C), Ps).

% El lugar que se atiende no aparece entre los pospuestos.
test(el_ganador_no_es_pospuesto, [fail]) :-
    pospuesto([l95,l96,l97], _, _).

:- end_tests(situacion4d).
