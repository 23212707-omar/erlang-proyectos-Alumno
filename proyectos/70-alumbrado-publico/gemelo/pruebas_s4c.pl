% Pruebas de la situación 4, paso C: orden de atención y decisión con su regla.
% Se corren con:
%   swipl -g run_tests -t halt pruebas_s4c.pl

:- use_module(library(plunit)).
:- consult(zona_s4).
:- use_module(reglas).

:- begin_tests(situacion4c).

cambiar_ahora(H) :-
    retractall(user:ahora(_)),
    assertz(user:ahora(H)).

% --- Orden de atención: 1) la ya vencida; 2) mayor peso; 3) la más antigua -------------------

% A las 100 ninguna venció: manda el peso (tramo 6, clínica 1) y entre las de peso 0 la más
% antigua (Fresnos, 40 h) va antes que Pinos (30 h).
test(orden_a_las_100,
     O == [[l95,l96,l97], [l90], [l100,l101], [l110]]) :-
    orden_atencion(O).

% A las 133 el tramo y Fresnos están vencidos. Fresnos, aunque pese 0, va antes que la clínica
% (peso 1) porque ya venció: la meta es un compromiso.
test(orden_a_las_133,
     [setup(cambiar_ahora(133)), cleanup(cambiar_ahora(100)),
      true(O == [[l95,l96,l97], [l100,l101], [l90], [l110]])]) :-
    orden_atencion(O).

% --- Desempate: quién gana entre dos y qué regla lo decidió -----------------------------------

test(gana_por_peso, [true((G, R) == ([l95,l96,l97], mayor_peso))]) :-
    desempate([l95,l96,l97], [l90], G, R).

% Con el mismo peso (0) gana la más antigua.
test(gana_por_antiguedad, [true((G, R) == ([l100,l101], mas_antigua))]) :-
    desempate([l100,l101], [l110], G, R).

% El orden de los argumentos no importa.
test(desempate_simetrico, [true((G, R) == ([l100,l101], mas_antigua))]) :-
    desempate([l110], [l100,l101], G, R).

% A las 107 solo el tramo está vencido: esa es la regla que decide.
test(gana_por_vencida,
     [setup(cambiar_ahora(107)), cleanup(cambiar_ahora(100)),
      true((G, R) == ([l95,l96,l97], ya_vencida))]) :-
    desempate([l95,l96,l97], [l90], G, R).

% --- La decisión: el primero del orden y la regla que lo separó del segundo -------------------

test(decision_a_las_100,
     [true((D, R) == (atender([l95,l96,l97]), mayor_peso))]) :-
    decision(D, R).

test(decision_a_las_107,
     [setup(cambiar_ahora(107)), cleanup(cambiar_ahora(100)),
      true((D, R) == (atender([l95,l96,l97]), ya_vencida))]) :-
    decision(D, R).

% Una sola decisión.
test(una_sola_decision, Ds == [atender([l95,l96,l97])]) :-
    findall(D, decision(D, _), Ds).

:- end_tests(situacion4c).
