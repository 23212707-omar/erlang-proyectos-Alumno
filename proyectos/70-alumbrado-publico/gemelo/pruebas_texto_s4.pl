% Pruebas del texto en español de la situación 4, Paso 0/Paso 1.
% Se corren con:
%   swipl -g run_tests -t halt pruebas_texto_s4.pl

:- use_module(library(plunit)).
:- use_module(library(aggregate)).
:- use_module(texto).

:- begin_tests(texto_s4).

test(frase_atender_por_peso,
     T == "Se atiende el grupo l95, l96 y l97 de la calle olmos: tiene mayor peso que las demás fallas.") :-
    en_espanol(atender([l95,l96,l97], olmos, mayor_peso), T).

test(frase_atender_por_vencida,
     T == "Se atiende el grupo l95, l96 y l97 de la calle olmos: ya venció la meta de atención.") :-
    en_espanol(atender([l95,l96,l97], olmos, ya_vencida), T).

test(frase_atender_un_solo_grupo,
     T == "Se atiende el grupo l90 de la calle cedros: es la única falla pendiente.") :-
    en_espanol(atender([l90], cedros, unica), T).

test(frase_pospuesto_cumple,
     T == "El grupo l90 de la calle cedros queda pospuesto: si espera un día cumple la meta con 38 horas de holgura; para atenderlo también haría falta una visita más, o que pese más de 6.") :-
    en_espanol(pospuesto([l90], cedros, cumple_meta(38),
                         [capacidad_extra(1),peso_mayor_que(6)]), T).

test(frase_pospuesto_incumple,
     T == "El grupo l100 y l101 de la calle fresnos queda pospuesto: si espera un día incumple la meta por 18 horas; para atenderlo también haría falta una visita más, o que pese más de 6.") :-
    en_espanol(pospuesto([l100,l101], fresnos, incumple_meta(18),
                         [capacidad_extra(1),peso_mayor_que(6)]), T).

test(frase_cambio_vencida_y_peso,
     T == "El grupo l90 de la calle cedros queda pospuesto: si espera un día cumple la meta con 31 horas de holgura; para atenderlo también haría falta una visita más, o que esté vencida y pese más de 6.") :-
    en_espanol(pospuesto([l90], cedros, cumple_meta(31),
                         [capacidad_extra(1),vencida_y_peso_mayor_que(6)]), T).

test(una_sola_frase_por_termino, N == 1) :-
    aggregate_all(count,
                  en_espanol(atender([l95,l96,l97], olmos, mayor_peso), _Texto),
                  N).

test(fallback,
     T == "No hay una frase en español para este resultado.") :-
    en_espanol(desconocido, T).

:- end_tests(texto_s4).
