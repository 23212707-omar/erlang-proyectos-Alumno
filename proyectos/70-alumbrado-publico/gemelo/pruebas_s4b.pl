% Pruebas de la situación 4, paso B: peso del lugar, antigüedad y cercanía a la meta de 72 h.
% Se corren con:
%   swipl -g run_tests -t halt pruebas_s4b.pl

:- use_module(library(plunit)).
:- consult(zona_s4).
:- use_module(reglas).

:- begin_tests(situacion4b).

% Para probar otras horas se cambia el «ahora» (es un hecho dinámico) y se restaura al terminar.
cambiar_ahora(H) :-
    retractall(user:ahora(_)),
    assertz(user:ahora(H)).

% --- Peso del lugar: suma de los sitios de sus luminarias (+1 si es tramo oscuro) -------------

% Olmos: primaria (3) + cruce peligroso (2) + tramo oscuro (1).
test(peso_del_tramo, P == 6) :-
    peso_grupo([l95,l96,l97], P).

test(peso_de_la_clinica, P == 1) :-
    peso_grupo([l90], P).

test(peso_sin_sitios, P == 0) :-
    peso_grupo([l100,l101], P).

% l110 no tiene sitio; el cruce está en l112, que está ENCENDIDA y no pertenece al grupo.
test(sitio_de_una_encendida_no_suma, P == 0) :-
    peso_grupo([l110], P).

% --- Antigüedad: horas desde la falla más antigua del grupo -----------------------------------

test(antiguedad_del_tramo, A == 66) :-       % 100 - 34 (l95 es la más antigua)
    antiguedad_grupo([l95,l96,l97], A).

test(antiguedad_de_la_clinica, A == 10) :-
    antiguedad_grupo([l90], A).

test(antiguedad_de_fresnos, A == 40) :-
    antiguedad_grupo([l100,l101], A).

test(antiguedad_de_pinos, A == 30) :-
    antiguedad_grupo([l110], A).

% --- Margen: horas que faltan para cumplir la meta (negativo = ya pasó) ----------------------

test(margen_del_tramo, M == 6) :-
    margen_meta([l95,l96,l97], M).

test(margen_de_la_clinica, M == 62) :-
    margen_meta([l90], M).

% --- Vencida: la antigüedad pasó la meta (estrictamente) --------------------------------------

test(nada_vencido_a_la_hora_100, [fail]) :-
    vencida([l95,l96,l97]).

% A las 106 el tramo lleva justo 72 h: todavía no está vencido.
test(justo_en_la_meta_no_esta_vencida,
     [setup(cambiar_ahora(106)), cleanup(cambiar_ahora(100)), fail]) :-
    vencida([l95,l96,l97]).

% A las 107 lleva 73 h: vencida.
test(un_minuto_despues_esta_vencida,
     [setup(cambiar_ahora(107)), cleanup(cambiar_ahora(100)), true]) :-
    vencida([l95,l96,l97]).

% A las 133 Fresnos lleva 73 h (vencida) y la clínica 43 h (no).
test(vencida_a_las_133,
     [setup(cambiar_ahora(133)), cleanup(cambiar_ahora(100)), true]) :-
    vencida([l100,l101]).

test(clinica_no_vencida_a_las_133,
     [setup(cambiar_ahora(133)), cleanup(cambiar_ahora(100)), fail]) :-
    vencida([l90]).

:- end_tests(situacion4b).
