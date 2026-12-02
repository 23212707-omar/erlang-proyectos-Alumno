% Pruebas de la situación 4, paso A: ¿desde cuándo está apagada y qué luminarias forman un tramo?
% Se corren con:
%   swipl -g run_tests -t halt pruebas_s4.pl
% Al principio fallan (fase «roja»); si un predicado no existe, el error cuenta como fallo.

:- use_module(library(plunit)).
:- consult(zona_s4).
:- use_module(reglas).

:- begin_tests(situacion4).

% --- ¿Desde cuándo está apagada? -------------------------------------------------------------
% Es la hora de la primera lectura sin corriente de la racha actual: las lecturas fuera de rango
% posteriores a la última lectura con corriente (o todas, si nunca tuvo corriente).

test(desde_una_sola_racha, D == 34) :-
    apagada_desde(l95, D).

% l96 tenía corriente en la hora 20: la racha apagada empieza en la 40, no en la 20.
test(desde_despues_de_tener_corriente, D == 40) :-
    apagada_desde(l96, D).

test(desde_l97, D == 50) :-
    apagada_desde(l97, D).

test(desde_clinica, D == 90) :-
    apagada_desde(l90, D).

% l89 está encendida (su última lectura tiene corriente): no hay «desde».
test(encendida_no_tiene_desde, [fail]) :-
    apagada_desde(l89, _).

% --- Grupos de apagadas contiguas (cada grupo es un lugar donde ir) ---------------------------

% Solo cuentan las apagadas con certeza; las encendidas (l89, l91, l98, l99, l102, l103, l111,
% l112) cortan el grupo. Cada grupo sale como lista ordenada.
test(todos_los_grupos,
     Gs == [[l100,l101], [l110], [l90], [l95,l96,l97]]) :-
    findall(G, grupo_apagado(G), Xs),
    sort(Xs, Gs).

% Una sola respuesta por grupo (cada grupo sale una vez, no una por cada luminaria).
test(sin_grupos_repetidos, N == 4) :-
    findall(G, grupo_apagado(G), Xs),
    length(Xs, N).

% --- Tramo oscuro: 3 o más apagadas contiguas ------------------------------------------------

test(tramo_oscuro_de_olmos, all(G == [[l95,l96,l97]])) :-
    tramo_oscuro(G).

% Dos apagadas seguidas todavía no son un tramo oscuro.
test(dos_seguidas_no_es_tramo, [fail]) :-
    tramo_oscuro([l100,l101]).

% Una apagada entre dos encendidas tampoco.
test(una_sola_no_es_tramo, [fail]) :-
    tramo_oscuro([l90]).

:- end_tests(situacion4).
