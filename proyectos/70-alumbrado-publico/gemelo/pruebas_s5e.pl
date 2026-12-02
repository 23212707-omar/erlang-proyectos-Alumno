% Pruebas de la situación 5, paso E: qué recurso falta cuando no hay plan.
% Mismo escenario del incidente (zona_s5b). Se corren con:
%   swipl -g run_tests -t halt pruebas_s5e.pl

:- use_module(library(plunit)).
:- consult(zona_s5b).
:- use_module(reglas).

:- begin_tests(situacion5e).

cambiar_ahora(H) :-
    retractall(user:ahora(_)),
    assertz(user:ahora(H)).

% A las 206 quedan 120 minutos y las dos visitas necesitan 180 en el mejor orden (Olmos y luego
% Fresnos): faltan 60 minutos de cuadrilla. O, si cuadrilla2 recuperara su camión (a las 206
% le quedarían 120 minutos desde el depósito), sí habría plan.
test(falta_a_las_206,
     [setup(cambiar_ahora(206)), cleanup(cambiar_ahora(205)),
      true(F == [minutos(60), camion(cuadrilla2)])]) :-
    resultado_dia(sin_plan(_, _, F)).

% A las 207 solo quedan 60 minutos: el mejor orden pide 180, faltan 120. Y aunque cuadrilla2
% recuperara el camión, solo le quedarían 60 minutos (Olmos desde el depósito pide 105): el
% camión no resuelve nada, así que no se ofrece como solución.
test(falta_a_las_207,
     [setup(cambiar_ahora(207)), cleanup(cambiar_ahora(205)),
      true(F == [minutos(120)])]) :-
    resultado_dia(sin_plan(_, _, F)).

% Si hay plan, no hay nada que faltar: el resultado es plan(...) y no tiene «falta».
test(con_plan_no_hay_falta, [fail]) :-
    resultado_dia(sin_plan(_, _, _)).

:- end_tests(situacion5e).
