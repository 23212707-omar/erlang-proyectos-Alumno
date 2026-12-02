% Pruebas del mapa para la situación 5: tramo/2, altura/2 y sitio/2.
% Se corren con:
%   swipl -g run_tests -t halt pruebas_mapa_s5.pl

:- use_module(library(plunit)).
:- consult(zona_s5).
:- use_module(reglas).

:- begin_tests(mapa_s5).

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

test(hechos_disponibles) :-
    mapa(Calles),
    Calles \== [],
    current_predicate(user:tramo/2),
    current_predicate(user:altura/2),
    current_predicate(user:sitio/2),
    \+ current_predicate(user:referencia/2).

test(todas_las_luminarias_una_vez) :-
    mapa(Calles),
    ids_de_calles(Calles, Ids),
    length(Ids, 21),
    msort(Ids, Ordenados),
    Ordenados == [l301,l302,l303,l304,l305,l306,
                  l307,l308,l309,l310,l311,l312,
                  l313,l314,l315,l316,l317,l318,
                  l320,l321,l322].

test(todas_las_calles_por_contiguidad) :-
    mapa(Calles),
    forall(member(calle(_,Tipo,_), Calles), Tipo == contiguidad).

test(orden_cedros, Ids == [l307,l308,l309,l310,l311,l312]) :-
    ids_calle(cedros, Ids).

test(poste_alto,
     true((member(mapa_luminaria(l309,cedros,c32,t32,8,[primaria],[],_), Ls)))) :-
    mapa(Calles),
    member(calle(cedros,_,Ls), Calles).

test(luminaria_baja_con_clinica,
     true((member(mapa_luminaria(l322,fresnos,c33,t33,5,[clinica],[],_), Ls)))) :-
    mapa(Calles),
    member(calle(fresnos,_,Ls), Calles).

:- end_tests(mapa_s5).
