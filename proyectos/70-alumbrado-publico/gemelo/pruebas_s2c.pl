% Pruebas de la situación 2, paso C: ¿el reporte es efecto del circuito caído o falla propia?
% Se corren con:
%   swipl -g run_tests -t halt pruebas_s2c.pl
% Al principio deben fallar todas (fase «roja»).

:- use_module(library(plunit)).
:- consult(zona_s2).
:- use_module(reglas).

:- begin_tests(situacion2c).

% ra: la luminaria l6 no tiene sensor y su circuito c2 está caído: es efecto del tablero t2.
test(sin_sensor_en_circuito_caido_es_efecto, C == efecto(t2)) :-
    causa_reporte(ra, C).

% rb: ambiguo entre l5, l6 y l7, pero las tres son de c2 (caído): sigue siendo efecto de t2,
% aunque no sepamos cuál poste es.
test(ambiguo_del_mismo_circuito_caido_es_efecto, C == efecto(t2)) :-
    causa_reporte(rb, C).

% rc: l8 tiene su propio sensor sin corriente, pero su circuito está caído: es efecto del tablero.
test(con_sensor_en_circuito_caido_es_efecto, C == efecto(t2)) :-
    causa_reporte(rc, C).

% rd: l13 sin corriente en un circuito con energía (c3): falla propia de l13.
test(circuito_con_energia_es_falla_propia, C == falla_propia(l13)) :-
    causa_reporte(rd, C).

% re: l16 está en c4 (sospechoso): puede ser efecto del tablero t4, pero no está confirmado.
test(circuito_sospechoso_es_posible_efecto, C == posible_efecto(t4)) :-
    causa_reporte(re, C).

% rf: ambiguo entre luminarias de c2 y de c3: no se puede decir.
test(ambiguo_entre_circuitos_es_indeterminada, C == indeterminada) :-
    causa_reporte(rf, C).

% El camino de la causa hasta la luminaria: tablero, circuito, luminaria.
test(camino_hasta_la_luminaria, P == [t2, c2, l7]) :-
    camino(l7, P).

test(camino_de_otra_luminaria, P == [t4, c4, l16]) :-
    camino(l16, P).

test(una_sola_causa, Cs == [efecto(t2)]) :-
    findall(C, causa_reporte(ra, C), Cs).

:- end_tests(situacion2c).
