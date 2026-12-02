% Pruebas de la situación 3, paso C: ¿qué otros cierres de la cuadrilla conviene revisar?
% Se corren con:
%   swipl -g run_tests -t halt pruebas_s3c.pl
% Las marcadas con [fail] pasan trivialmente mientras el predicado no exista.

:- use_module(library(plunit)).
:- consult(zona_s3).
:- use_module(reglas).

:- begin_tests(situacion3c).

% l30 (cierre dudoso, circuito c7 con energía): se revisan los otros cierres de la cuadrilla1
% hechos a 24 horas o menos (hora 76 a 124) que no estén confirmados.
%   - l33 (hora 101): contradicho por reincidencia, va primero.
%   - l40 (hora 98) y l32 (hora 100): sin verificar, después, por hora.
%   - NO salen: l41 (confirmado), l42 (hora 30, fuera de la ventana), y los cierres de otras
%     cuadrillas aunque estén en la ventana (l31, l50, l52).
test(revision_de_l30,
     R == revisar([ cierre(l33, 101, contradicho),
                    cierre(l40,  98, sin_verificar),
                    cierre(l32, 100, sin_verificar) ])) :-
    revision(l30, 100, R).

% Lo mismo desde l33: sale l30 (contradicho) en lugar de l33.
test(revision_de_l33,
     R == revisar([ cierre(l30, 100, contradicho),
                    cierre(l40,  98, sin_verificar),
                    cierre(l32, 100, sin_verificar) ])) :-
    revision(l33, 101, R).

% l50: cierre dudoso, pero su circuito c8 está caído: es el tablero, no la cuadrilla.
test(circuito_caido_explica_el_cierre, R == explicado(circuito(c8))) :-
    revision(l50, 100, R).

% l38: cierre dudoso en un circuito solo «sospechoso»: eso NO exonera a la cuadrilla.
% Se revisa el otro cierre de cuadrilla3 en la ventana: l39 (débil cuenta como sin verificar).
test(circuito_sospechoso_no_exonera,
     R == revisar([cierre(l39, 62, sin_verificar)])) :-
    revision(l38, 60, R).

% Sin otros cierres cercanos de la misma cuadrilla, la lista va vacía.
test(sin_otros_cierres_cercanos, R == revisar([])) :-
    revision(l46, 190, R).

% La revisión solo se dispara con un cierre contradicho.
test(confirmado_no_dispara_revision, [fail]) :-
    revision(l31, 100, _).

test(sin_verificar_no_dispara_revision, [fail]) :-
    revision(l32, 100, _).

% Una sola respuesta.
test(una_sola_revision, Rs == [revisar([cierre(l39, 62, sin_verificar)])]) :-
    findall(R, revision(l38, 60, R), Rs).

:- end_tests(situacion3c).
