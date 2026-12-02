% Pruebas de la situación 3, paso A: ¿cómo quedó cada cierre?
% Se corren con:
%   swipl -g run_tests -t halt pruebas_s3.pl
% Al principio fallan las que dependen de reglas nuevas (fase «roja»). Las marcadas con [fail]
% pasan trivialmente mientras el predicado no exista.

:- use_module(library(plunit)).
:- consult(zona_s3).
:- use_module(reglas).

:- begin_tests(situacion3).

% --- Los cierres salen de los eventos «reparada» -------------------------------------------

test(cierres_de_la_cuadrilla1, Ls == [l30-100, l32-100, l33-101, l40-98, l41-102, l42-30]) :-
    findall(L-H, cierre(L, cuadrilla1, H), Xs),
    msort(Xs, Ls).

% --- ¿El cierre es dudoso? (lecturas DESPUÉS del cierre, ninguna con corriente) -------------

% l30: tres lecturas posteriores, todas en 0: evidencia fuerte.
test(dudoso_fuerte, F == fuerte) :-
    cierre_dudoso(l30, 100, F).

% l39: una sola lectura posterior en 0: evidencia débil.
test(dudoso_debil, F == debil) :-
    cierre_dudoso(l39, 62, F).

% l33 no tiene sensor: sin lecturas no hay nada que contradiga el cierre.
test(sin_lecturas_no_es_dudoso, [fail]) :-
    cierre_dudoso(l33, 101, _).

% l31: volvió la corriente después del cierre, no es dudoso.
test(confirmado_no_es_dudoso, [fail]) :-
    cierre_dudoso(l31, 100, _).

% --- ¿Es reincidencia? (reporte asignado a la luminaria, a menos de 168 horas del cierre) ---

test(reincidencia_dentro_de_la_semana, all(R == [rp3])) :-
    reincidencia(l33, 101, R).

% rp0 es del hora 90, antes del cierre de l32 (hora 100): no cuenta.
test(reporte_anterior_al_cierre_no_cuenta, [fail]) :-
    reincidencia(l32, 100, _).

% rp6 llega justo a las 168 horas del cierre de l42: «menos de una semana» es estricto.
test(justo_una_semana_no_cuenta, [fail]) :-
    reincidencia(l42, 30, _).

% --- Estado del cierre: confirmado, contradicho o sin_verificar -----------------------------

% l31 tiene reincidencia (rp2), pero la corriente volvió: el cierre se confirma de todos modos.
test(confirmado_aunque_haya_reincidencia, E == confirmado) :-
    estado_cierre(l31, 100, E).

test(confirmado_por_lectura, E == confirmado) :-
    estado_cierre(l41, 102, E).

test(contradicho_por_lecturas, E == contradicho) :-
    estado_cierre(l30, 100, E).

test(contradicho_por_reincidencia, E == contradicho) :-
    estado_cierre(l33, 101, E).

% l32: sin sensor, el único reporte es anterior al cierre.
test(sin_verificar_por_reporte_anterior, E == sin_verificar) :-
    estado_cierre(l32, 100, E).

test(sin_verificar_sin_nada, E == sin_verificar) :-
    estado_cierre(l40, 98, E).

test(sin_verificar_justo_una_semana, E == sin_verificar) :-
    estado_cierre(l42, 30, E).

% Evidencia débil (una sola lectura en 0) no basta para contradecir el cierre.
test(debil_sin_reporte_es_sin_verificar, E == sin_verificar) :-
    estado_cierre(l39, 62, E).

:- end_tests(situacion3).
