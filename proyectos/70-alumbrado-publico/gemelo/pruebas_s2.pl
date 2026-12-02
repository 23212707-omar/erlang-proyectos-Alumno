% Pruebas de la situación 2. Se corren con:
%   swipl -g run_tests -t halt pruebas_s2.pl
% Al principio fallan las que dependen de reglas nuevas (fase «roja»). Las marcadas con [fail]
% pasan trivialmente mientras el predicado no exista.

:- use_module(library(plunit)).
:- consult(zona_s2).
:- use_module(reglas).

:- begin_tests(situacion2).

% --- Estado de cada circuito (la tabla de cinco casos) ---------------------------------

% c2: tres sensores sin corriente, ninguno con corriente.
test(circuito_caido, E == caido) :-
    estado_circuito(c2, E).

% c3: dos sensores con corriente descartan la caída del tablero.
test(circuito_con_energia, E == con_energia) :-
    estado_circuito(c3, E).

% c4: un solo sensor sin corriente: puede ser una lámpara o el tablero.
test(un_solo_sensor_es_sospechoso, E == sospechoso(un_solo_sensor)) :-
    estado_circuito(c4, E).

% c5: dos sin corriente y uno con corriente: los sensores se contradicen.
test(sensores_contradictorios, E == sospechoso(contradiccion)) :-
    estado_circuito(c5, E).

% c6: un solo sensor, con corriente: nada indica una caída.
test(sin_evidencia_de_caida, E == sin_evidencia) :-
    estado_circuito(c6, E).

% --- La causa común: el tablero --------------------------------------------------------

test(tablero_sin_energia) :-
    tablero_sin_energia(t2).

test(tablero_con_energia_no_aplica, [fail]) :-
    tablero_sin_energia(t3).

% --- Qué luminarias están apagadas, y con qué certeza ------------------------------------

% Con sensor sin corriente: medida directa.
test(apagada_por_su_sensor, N == certeza(sensor)) :-
    apagada(l5, N).

test(apagada_con_sensor_en_circuito_con_energia, N == certeza(sensor)) :-
    apagada(l13, N).

% Sin sensor, en un circuito caído: se deduce con certeza (nadie la midió ni la reportó).
test(sin_sensor_en_circuito_caido, N == certeza(circuito(c2))) :-
    apagada(l7, N).

% Sin sensor, en un circuito sospechoso: solo probable.
test(sin_sensor_en_circuito_sospechoso, N == probable(circuito(c4))) :-
    apagada(l16, N).

test(sin_sensor_en_circuito_contradictorio, N == probable(circuito(c5))) :-
    apagada(l21, N).

% Sin sensor, en un circuito con energía o sin evidencia: no se sabe nada de ella.
test(sin_sensor_en_circuito_con_energia_no_se_sabe, [fail]) :-
    apagada(l14, _).

test(sin_sensor_sin_evidencia_no_se_sabe, [fail]) :-
    apagada(l23, _).

% Con sensor y con corriente: está encendida.
test(con_corriente_no_esta_apagada, [fail]) :-
    apagada(l20, _).

test(todas_las_apagadas) :-
    findall(L, apagada(L, _), Xs), sort(Xs, S),
    sort([l5,l6,l7,l8,l9,l10,l13,l15,l16,l17,l18,l19,l21], E),
    S == E.

:- end_tests(situacion2).
