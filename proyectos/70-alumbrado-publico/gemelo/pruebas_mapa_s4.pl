% Pruebas del mapa para la situación 4: tramo/2 y sitio/2, sin altura/2.
% Se corren con:
%   swipl -g run_tests -t halt pruebas_mapa_s4.pl

:- use_module(library(plunit)).
:- consult(zona_s4).
:- use_module(reglas).

:- begin_tests(mapa_s4).

ids_calle(Calle, Ids) :-
    mapa(Calles),
    member(calle(Calle,_,Ls), Calles),
    ids_de_luminarias(Ls, Ids).

ids_de_luminarias([], []).
ids_de_luminarias([mapa_luminaria(L,_,_,_,_,_,_,_)|Resto], [L|Ids]) :-
    ids_de_luminarias(Resto, Ids).

ids_de_calles([], []).
ids_de_calles([calle(_,_,Ls)|Resto], Ids) :-
    ids_de_luminarias(Ls, IdsCalle),
    ids_de_calles(Resto, IdsResto),
    append(IdsCalle, IdsResto, Ids).

estados_de_luminarias([], []).
estados_de_luminarias([mapa_luminaria(_,_,_,_,_,_,_,E)|Resto], [E|Estados]) :-
    estados_de_luminarias(Resto, Estados).

estados_de_calles([], []).
estados_de_calles([calle(_,_,Ls)|Resto], Estados) :-
    estados_de_luminarias(Ls, EstadosCalle),
    estados_de_calles(Resto, EstadosResto),
    append(EstadosCalle, EstadosResto, Estados).

nombres_calles([], []).
nombres_calles([calle(Calle,_,_)|Resto], [Calle|Calles]) :-
    nombres_calles(Resto, Calles).

test(todas_las_luminarias_una_vez) :-
    mapa(Calles),
    ids_de_calles(Calles, Ids),
    length(Ids, 15),
    msort(Ids, Ordenados),
    Ordenados == [l100,l101,l102,l103,l110,l111,l112,
                  l89,l90,l91,l95,l96,l97,l98,l99].

test(cada_luminaria_con_estado) :-
    mapa(Calles),
    estados_de_calles(Calles, Estados),
    length(Estados, 15),
    forall(member(E, Estados),
           member(E, [apagada_certeza,apagada_probable,
                      encendida,se_desconoce])).

test(calles_en_orden_de_aparicion, Calles == [cedros,olmos,fresnos,pinos]) :-
    mapa(Mapa),
    nombres_calles(Mapa, Calles).

test(orden_cedros, Ids == [l89,l90,l91]) :-
    ids_calle(cedros, Ids).

test(orden_olmos, Ids == [l95,l96,l97,l98,l99]) :-
    ids_calle(olmos, Ids).

test(orden_fresnos, Ids == [l100,l101,l102,l103]) :-
    ids_calle(fresnos, Ids).

test(orden_pinos, Ids == [l110,l111,l112]) :-
    ids_calle(pinos, Ids).

test(clinica_apagada,
     true((member(mapa_luminaria(l90,cedros,c20,t20,none,[clinica],[],apagada_certeza), Ls)))) :-
    mapa(Calles),
    member(calle(cedros,_,Ls), Calles).

test(encendida_con_cruce,
     true((member(mapa_luminaria(l112,pinos,c23,t23,none,[cruce_peligroso],[],encendida), Ls)))) :-
    mapa(Calles),
    member(calle(pinos,_,Ls), Calles).

:- end_tests(mapa_s4).
