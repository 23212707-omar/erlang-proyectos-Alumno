% Pruebas del mapa para la situación 2: sin tramo/2, sin altura/2 y sin sitio/2.
% Se corren con:
%   swipl -g run_tests -t halt pruebas_mapa_s2.pl

:- use_module(library(plunit)).
:- consult(zona_s2).
:- use_module(reglas).

:- begin_tests(mapa_s2).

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

test(sin_hechos_opcionales) :-
    mapa(Calles),
    Calles \== [],
    \+ current_predicate(user:tramo/2),
    \+ current_predicate(user:altura/2),
    \+ current_predicate(user:sitio/2).

test(mapa_sin_error_de_existencia) :-
    mapa(Calles),
    ids_de_calles(Calles, Ids),
    length(Ids, 20).

test(todas_las_calles_por_declaracion) :-
    mapa(Calles),
    forall(member(calle(_,Tipo,_), Calles), Tipo == declaracion).

test(orden_cedros_por_declaracion, Ids == [l8,l9,l10,l24]) :-
    ids_calle(cedros, Ids).

test(orden_pinos_por_declaracion, Ids == [l5,l6,l7]) :-
    ids_calle(pinos, Ids).

test(sin_altura_ni_sitio, true((member(mapa_luminaria(l8,cedros,c2,t2,none,[],[mercado],_), Ls)))) :-
    mapa(Calles),
    member(calle(cedros,_,Ls), Calles).

:- end_tests(mapa_s2).
