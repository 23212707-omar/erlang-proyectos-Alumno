% Pruebas de la situación 3, paso B: ¿por qué falló otra vez? (causa de la reincidencia)
% Se corren con:
%   swipl -g run_tests -t halt pruebas_s3b.pl
% Las marcadas con [fail] pasan trivialmente mientras el predicado no exista.

:- use_module(library(plunit)).
:- consult(zona_s3).
:- use_module(reglas).

:- begin_tests(situacion3b).

% rp1 (l30): reincidencia y las lecturas posteriores siguen en 0: el cierre fue dudoso.
test(misma_falla_cierre_dudoso, C == cierre_dudoso) :-
    causa_reincidencia(rp1, C).

% rp2 (l31): reincidencia, pero la corriente volvió después del cierre: falla nueva.
test(falla_nueva, C == falla_nueva) :-
    causa_reincidencia(rp2, C).

% rp3 (l33): reincidencia (lo dice el reloj), pero sin sensor no se sabe por qué.
test(sin_sensor_no_se_sabe, C == no_se_sabe) :-
    causa_reincidencia(rp3, C).

% rp7 (l46): reincidencia con una sola lectura en 0: el cierre es dudoso, pero débil.
test(cierre_dudoso_debil, C == cierre_dudoso_debil) :-
    causa_reincidencia(rp7, C).

% rp0 es anterior al cierre: no es reincidencia, no hay causa que dar.
test(reporte_anterior_al_cierre, [fail]) :-
    causa_reincidencia(rp0, _).

% rp5 es de una luminaria (l45) que nunca se cerró.
test(luminaria_sin_cierre, [fail]) :-
    causa_reincidencia(rp5, _).

% rp6 llega justo a las 168 horas: ya no es reincidencia.
test(justo_una_semana, [fail]) :-
    causa_reincidencia(rp6, _).

% Una sola causa por reporte (sin respuestas contradictorias).
test(una_sola_causa, Cs == [cierre_dudoso]) :-
    findall(C, causa_reincidencia(rp1, C), Cs).

:- end_tests(situacion3b).
