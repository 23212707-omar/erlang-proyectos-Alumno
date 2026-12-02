% Pruebas de la explicación estructurada de la situación 4, Paso 1.
% Se corren con:
%   swipl -g run_tests -t halt pruebas_s4_decision.pl

:- use_module(library(plunit)).
:- consult(zona_s4).
:- use_module(reglas).

:- begin_tests(situacion4_decision).

cambiar_ahora(H) :-
    retractall(user:ahora(_)),
    assertz(user:ahora(H)).

test(calle_del_tramo, C == olmos) :-
    calle_grupo([l95,l96,l97], C).

test(calle_de_fresnos, C == fresnos) :-
    calle_grupo([l100,l101], C).

test(indicios_del_tramo,
     I == [ indicio(tramo_oscuro, [l95,l96,l97]),
            indicio(sitio, l95, primaria),
            indicio(sitio, l97, cruce_peligroso) ]) :-
    indicios_grupo([l95,l96,l97], I).

test(indicios_de_grupo_sin_sitio, I == []) :-
    indicios_grupo([l110], I).

test(detalle_del_tramo_a_las_100,
     D == grupo([l95,l96,l97], olmos, 6, 66, 6, false, true)) :-
    detalle_grupo([l95,l96,l97], D).

test(detalle_de_la_clinica_a_las_100,
     D == grupo([l90], cedros, 1, 10, 62, false, false)) :-
    detalle_grupo([l90], D).

test(explicacion_a_las_100,
     E == explicacion(
              mayor_peso,
              72,
              comparacion(
                  grupo([l95,l96,l97], olmos, 6, 66, 6, false, true),
                  grupo([l90], cedros, 1, 10, 62, false, false)),
              [ indicio(tramo_oscuro, [l95,l96,l97]),
                indicio(sitio, l95, primaria),
                indicio(sitio, l97, cruce_peligroso),
                indicio(sitio, l90, clinica)
              ])) :-
    explicacion_decision(E).

test(explicacion_a_las_107,
     [setup(cambiar_ahora(107)), cleanup(cambiar_ahora(100)),
      true(E == explicacion(
                   ya_vencida,
                   72,
                   comparacion(
                       grupo([l95,l96,l97], olmos, 6, 73, -1, true, true),
                       grupo([l90], cedros, 1, 17, 55, false, false)),
                   [ indicio(tramo_oscuro, [l95,l96,l97]),
                     indicio(sitio, l95, primaria),
                     indicio(sitio, l97, cruce_peligroso),
                     indicio(sitio, l90, clinica)
                   ]))]) :-
    explicacion_decision(E).

:- end_tests(situacion4_decision).
