% Frases en español del gemelo. No decide: solo traduce términos ya decididos.
% Las plantillas viven aquí, nunca en el HTML ni en servidor.pl.
%
% Sin cortes ni if-then-else: para cada familia se cuenta si el término tiene
% plantilla (0 o 1) y se despacha por ese número en el primer argumento, así la
% indexación deja una sola respuesta y ningún punto de elección.

:- module(texto, [en_espanol/2]).
:- encoding(utf8).
:- use_module(library(aggregate)).
:- use_module(library(apply)).

% en_espanol(+Termino, -Texto)
% Traduce un resultado ya calculado por reglas.pl a una frase en español.
en_espanol(Termino, Texto) :-
    conocido(frase, Termino, K),
    frase(K, Termino, Texto).

frase(0, _Termino, "No hay una frase en español para este resultado.").
frase(1, Termino, Texto) :-
    plantilla(Termino, Texto).

plantilla(atender(Grupo, Calle, Regla), Texto) :-
    grupo_texto(Grupo, GrupoTexto),
    motivo_regla(Regla, Motivo),
    format(string(Texto),
           "Se atiende el grupo ~w de la calle ~w: ~w.",
           [GrupoTexto, Calle, Motivo]).
plantilla(pospuesto(Grupo, Calle, SiEspera, Cambios), Texto) :-
    grupo_texto(Grupo, GrupoTexto),
    espera_texto(SiEspera, Espera),
    cambios_texto(Cambios, CambiosTexto),
    format(string(Texto),
           "El grupo ~w de la calle ~w queda pospuesto: si espera un día ~w; para atenderlo también haría falta ~w.",
           [GrupoTexto, Calle, Espera, CambiosTexto]).

% conocido(+Familia, +Termino, -K): K = 1 si el término tiene plantilla; si no, 0.
conocido(Familia, Termino, K) :-
    aggregate_all(count, forma(Familia, Termino), K).

forma(frase, atender(_Grupo, _Calle, _Regla)).
forma(frase, pospuesto(_Grupo, _Calle, _SiEspera, _Cambios)).
forma(regla, ya_vencida).
forma(regla, mayor_peso).
forma(regla, mas_antigua).
forma(regla, unica).
forma(regla, empate_total).
forma(espera, cumple_meta(_Horas)).
forma(espera, incumple_meta(_Horas)).
forma(cambio, capacidad_extra(_N)).
forma(cambio, peso_mayor_que(_Peso)).
forma(cambio, antiguedad_mayor_que(_Horas)).
forma(cambio, vencida_y_peso_mayor_que(_Peso)).

% grupo_texto(+Luminarias, -Texto): «l95», «l95 y l96», «l95, l96 y l97».
grupo_texto([Unica], Texto) :-
    atom_string(Unica, Texto).
grupo_texto([Primera, Segunda|Resto], Texto) :-
    grupo_texto_varias(Resto, Primera, Segunda, Texto).

grupo_texto_varias([], Primera, Segunda, Texto) :-
    format(string(Texto), "~w y ~w", [Primera, Segunda]).
grupo_texto_varias([Tercera|Resto], Primera, Segunda, Texto) :-
    grupo_texto_varias(Resto, Segunda, Tercera, RestoTexto),
    format(string(Texto), "~w, ~w", [Primera, RestoTexto]).

% motivo_regla(+Regla, -Motivo)
motivo_regla(Regla, Motivo) :-
    conocido(regla, Regla, K),
    motivo(K, Regla, Motivo).

motivo(0, Regla, Motivo) :-
    format(string(Motivo), "la regla ~w lo decide", [Regla]).
motivo(1, Regla, Motivo) :-
    motivo_fijo(Regla, Motivo).

motivo_fijo(ya_vencida, "ya venció la meta de atención").
motivo_fijo(mayor_peso, "tiene mayor peso que las demás fallas").
motivo_fijo(mas_antigua, "es la falla más antigua").
motivo_fijo(unica, "es la única falla pendiente").
motivo_fijo(empate_total, "se eligió por orden estable tras un empate total").

% espera_texto(+SiEspera, -Texto)
espera_texto(SiEspera, Texto) :-
    conocido(espera, SiEspera, K),
    espera(K, SiEspera, Texto).

espera(0, Otro, Texto) :-
    format(string(Texto), "tiene un pronóstico desconocido (~w)", [Otro]).
espera(1, SiEspera, Texto) :-
    espera_fija(SiEspera, Texto).

espera_fija(cumple_meta(Horas), Texto) :-
    format(string(Texto), "cumple la meta con ~w horas de holgura", [Horas]).
espera_fija(incumple_meta(Horas), Texto) :-
    format(string(Texto), "incumple la meta por ~w horas", [Horas]).

% cambios_texto(+Cambios, -Texto): alternativas unidas con «, o».
cambios_texto(Cambios, Texto) :-
    maplist(cambio_texto, Cambios, Frases),
    atomic_list_concat(Frases, ', o ', Atomo),
    atom_string(Atomo, Texto).

cambio_texto(Cambio, Texto) :-
    conocido(cambio, Cambio, K),
    cambio(K, Cambio, Texto).

cambio(0, Otro, Texto) :-
    format(string(Texto), "el cambio ~w", [Otro]).
cambio(1, Cambio, Texto) :-
    cambio_fijo(Cambio, Texto).

cambio_fijo(capacidad_extra(N), Texto) :-
    Clase is min(N, 2),
    visitas_texto(Clase, N, Texto).
cambio_fijo(peso_mayor_que(Peso), Texto) :-
    format(string(Texto), "que pese más de ~w", [Peso]).
cambio_fijo(antiguedad_mayor_que(Horas), Texto) :-
    format(string(Texto), "que su falla sea más antigua que ~w horas", [Horas]).
cambio_fijo(vencida_y_peso_mayor_que(Peso), Texto) :-
    format(string(Texto), "que esté vencida y pese más de ~w", [Peso]).

visitas_texto(1, _N, "una visita más").
visitas_texto(2, N, Texto) :-
    format(string(Texto), "capacidad para ~w visitas más", [N]).
