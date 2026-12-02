% Reglas del gemelo, situación 1.
% Las escribimos juntas, una por una: primero en español, luego la prueba, luego la regla.

:- module(reglas, [veredicto/2, misma_falla/2, explicacion/2,
                   estado_circuito/2, tablero_sin_energia/1, apagada/2,
                   causa_reporte/2, camino/2]).

:- use_module(library(apply)).
:- use_module(library(lists)).

:- discontiguous veredicto/2, misma_falla/2, explicacion/2,
                 estado_circuito/2, tablero_sin_energia/1, apagada/2,
                 causa_reporte/2, camino/2.

% veredicto(+Reporte, -V)   V = asignado(L) | ambiguo([L,...]) | no_corroborado([L,...]) | sin_candidata
% misma_falla(+R1, +R2)     verdadero si apuntan a la misma luminaria y no hubo reparación entre los dos
% explicacion(+Reporte, -E) lista de indicios a favor y en contra

% palabras(+Texto, -Palabras)
% Pasa la dirección a minúsculas, la parte por espacios y signos de puntuación,
% descarta los trozos vacíos y devuelve la lista de palabras como átomos.
palabras(Texto, Palabras) :-
    string_lower(Texto, Minusculas),
    split_string(Minusculas, " \t\n\r.,;:!?¿¡\"'()[]-_/", "", Partes),
    exclude(==(""), Partes, Utiles),
    maplist(atom_string, Palabras, Utiles).

% calle_mencionada(+Palabras, -Calle)
% Una calle del mapa está mencionada si su nombre aparece como palabra del reporte.
calle_mencionada(Palabras, Calle) :-
    setof(C, L^Ci^(luminaria(L, C, Ci), memberchk(C, Palabras)), Calles),
    memberchk(Calle, Calles).

% lugares_mencionados(+Palabras, -Lugares)
% Un lugar conocido está mencionado si su nombre aparece como palabra del reporte.
lugares_mencionados(Palabras, Lugares) :-
    findall(Lugar, (lugar(Lugar), memberchk(Lugar, Palabras)), Lugares).

% candidatas(+Texto, -Candidatas)
% Si el reporte menciona un lugar conocido, son las luminarias de la calle con esa
% referencia; si no menciona ninguno, son todas las luminarias de la calle.
candidatas(Texto, Candidatas) :-
    palabras(Texto, Palabras),
    calle_mencionada(Palabras, Calle),
    lugares_mencionados(Palabras, Lugares),
    findall(Luminaria, candidata(Calle, Lugares, Luminaria), SinOrden),
    sort(SinOrden, Candidatas).

candidata(Calle, [], Luminaria) :-
    luminaria(Luminaria, Calle, _).
candidata(Calle, Lugares, Luminaria) :-
    Lugares \== [],
    luminaria(Luminaria, Calle, _),
    member(Lugar, Lugares),
    referencia(Luminaria, Lugar).

% ultima_lectura(+Luminaria, +Variable, -Valor, -Hora)
% Toma la lectura de esa variable con la mayor hora (la última conocida).
ultima_lectura(Luminaria, Variable, Valor, Hora) :-
    findall(H-V, lectura(Luminaria, Variable, V, H), Pares),
    Pares \== [],
    sort(0, @>=, Pares, [Hora-Valor | _]).

% estado_telemetria(+Luminaria, -Estado)
% Con la última lectura de corriente: dentro del rango es con_corriente, fuera es
% sin_corriente; si no hay ninguna lectura, es sin_sensor.
estado_telemetria(Luminaria, Estado) :-
    ultima_lectura(Luminaria, corriente, Valor, _),
    rango(corriente, Minimo, Maximo),
    (   Valor >= Minimo, Valor =< Maximo
    ->  Estado = con_corriente
    ;   Estado = sin_corriente
    ).
estado_telemetria(Luminaria, sin_sensor) :-
    \+ ultima_lectura(Luminaria, corriente, _, _).

% conservada(+Luminaria): no la descarta la telemetría.
conservada(Luminaria) :-
    estado_telemetria(Luminaria, sin_corriente).
conservada(Luminaria) :-
    estado_telemetria(Luminaria, sin_sensor).

% descartada(+Luminaria): la última lectura dice que tiene corriente.
descartada(Luminaria) :-
    estado_telemetria(Luminaria, con_corriente).

% poda(+Candidatas, -Conservadas, -Descartadas)
% Separa las candidatas: se conservan las sin_corriente y las sin_sensor, y se
% descartan las que están con_corriente.
poda(Candidatas, Conservadas, Descartadas) :-
    include(conservada, Candidatas, Conservadas),
    include(descartada, Candidatas, Descartadas).

% veredicto(+Reporte, -V)
% Tras la poda: una conservada -> asignado; varias -> ambiguo; ninguna pero había
% candidatas -> no_corroborado; ninguna desde el inicio -> sin_candidata.
veredicto(Reporte, V) :-
    reporte(Reporte, Texto, _),
    candidatas(Texto, Candidatas),
    poda(Candidatas, Conservadas, Descartadas),
    decidir(Conservadas, Descartadas, V).

decidir(Conservadas, Descartadas, V) :-
    (   Conservadas = [Luminaria]
    ->  V = asignado(Luminaria)
    ;   Conservadas = [_, _ | _]
    ->  V = ambiguo(Conservadas)
    ;   Descartadas \== []
    ->  V = no_corroborado(Descartadas)
    ;   V = sin_candidata
    ).

% horas_ordenadas(+H1, +H2, -Menor, -Mayor)
horas_ordenadas(H1, H2, Menor, Mayor) :-
    (   H1 =< H2
    ->  Menor = H1, Mayor = H2
    ;   Menor = H2, Mayor = H1
    ).

% misma_falla(+R1, +R2)
% Dos reportes distintos son la misma falla si ambos se asignan a la misma luminaria
% y no hay una reparación de esa luminaria estrictamente entre sus dos horas.
misma_falla(R1, R2) :-
    R1 \== R2,
    reporte(R1, _, Hora1),
    reporte(R2, _, Hora2),
    veredicto(R1, asignado(Luminaria)),
    veredicto(R2, asignado(Luminaria)),
    horas_ordenadas(Hora1, Hora2, Menor, Mayor),
    \+ ( evento(Luminaria, reparada(_), Hora),
         Hora > Menor,
         Hora < Mayor
       ).

% indicio_candidata(+Luminaria, -Indicio)
% Indica qué dice el sensor de esa candidata.
indicio_candidata(Luminaria, Indicio) :-
    (   estado_telemetria(Luminaria, con_corriente)
    ->  Indicio = descartada(Luminaria, con_corriente)
    ;   estado_telemetria(Luminaria, sin_corriente)
    ->  Indicio = sin_corriente(Luminaria)
    ;   Indicio = sin_sensor(Luminaria)
    ).

% explicacion(+Reporte, -Indicios)
% Lista la calle, los lugares conocidos mencionados, las candidatas iniciales y el
% estado de sensor de cada candidata.
explicacion(Reporte, Indicios) :-
    reporte(Reporte, Texto, _),
    palabras(Texto, Palabras),
    calle_mencionada(Palabras, Calle),
    lugares_mencionados(Palabras, Lugares),
    candidatas(Texto, Candidatas),
    findall(lugar(Lugar), member(Lugar, Lugares), IndiciosLugares),
    findall(Indicio,
            ( member(Luminaria, Candidatas),
              indicio_candidata(Luminaria, Indicio)
            ),
            IndiciosCandidatas),
    append([calle(Calle)], IndiciosLugares, Parte1),
    append(Parte1, [candidatas(Candidatas)], Parte2),
    append(Parte2, IndiciosCandidatas, Indicios).

% Situación 2: circuitos caídos o fallas sueltas.

% conteo_circuito(+Circuito, -Cero, -Con)
% Cuenta las luminarias del circuito con sensor sin_corriente (Cero) y con_corriente
% (Con). Las sin_sensor no cuentan.
conteo_circuito(Circuito, Cero, Con) :-
    findall(Estado,
            ( luminaria(Luminaria, _, Circuito),
              estado_telemetria(Luminaria, Estado)
            ),
            Estados),
    include(==(sin_corriente), Estados, Ceros),
    include(==(con_corriente), Estados, Cons),
    length(Ceros, Cero),
    length(Cons, Con).

% estado_circuito(+Circuito, -Estado)
% La tabla de cinco casos, en orden y sin solaparse. Determinista: enumera el
% circuito y decide con una cadena if-then-else.
estado_circuito(Circuito, Estado) :-
    circuito(Circuito, _),
    conteo_circuito(Circuito, Cero, Con),
    (   Con >= 2
    ->  Estado = con_energia
    ;   Con =:= 1, Cero >= 1
    ->  Estado = sospechoso(contradiccion)
    ;   Con =:= 0, Cero >= 2
    ->  Estado = caido
    ;   Con =:= 0, Cero =:= 1
    ->  Estado = sospechoso(un_solo_sensor)
    ;   Cero =:= 0, Con =< 1
    ->  Estado = sin_evidencia
    ).

% tablero_sin_energia(+Tablero)
% Verdadero si el tablero alimenta a un circuito caído.
tablero_sin_energia(Tablero) :-
    circuito(Circuito, Tablero),
    estado_circuito(Circuito, caido).

% apagada(+Luminaria, -Nivel)
% Sin corriente medida -> certeza(sensor). Sin sensor en circuito caído ->
% certeza(circuito(C)). Sin sensor en circuito sospechoso -> probable(circuito(C)).
% En cualquier otro caso falla (no se sabe). Enumera primero la luminaria, así
% también funciona con la luminaria sin ligar. Determinista, sin cortes.
apagada(Luminaria, Nivel) :-
    luminaria(Luminaria, _, Circuito),
    once(estado_telemetria(Luminaria, Estado)),
    (   Estado = sin_corriente
    ->  Nivel = certeza(sensor)
    ;   Estado = sin_sensor,
        estado_circuito(Circuito, EstadoCircuito),
        (   EstadoCircuito = caido
        ->  Nivel = certeza(circuito(Circuito))
        ;   EstadoCircuito = sospechoso(_)
        ->  Nivel = probable(circuito(Circuito))
        )
    ).

% causa_reporte(+Reporte, -Causa)
% Traduce el veredicto del reporte a su causa: efecto del tablero, posible efecto
% del tablero o falla propia; indeterminada si no se puede decidir. Falla para
% veredictos que no permiten atribuir una causa.
causa_reporte(Reporte, Causa) :-
    veredicto(Reporte, V),
    causa_de_veredicto(V, Causa).

causa_de_veredicto(asignado(Luminaria), Causa) :-
    luminaria(Luminaria, _, Circuito),
    circuito(Circuito, Tablero),
    estado_circuito(Circuito, Estado),
    causa_segun_estado(Estado, Tablero, Causa, falla_propia(Luminaria)).
causa_de_veredicto(ambiguo(Luminarias), Causa) :-
    circuitos_de(Luminarias, Circuitos),
    (   Circuitos = [Circuito]
    ->  circuito(Circuito, Tablero),
        estado_circuito(Circuito, Estado),
        causa_segun_estado(Estado, Tablero, Causa, indeterminada)
    ;   Causa = indeterminada
    ).

% causa_segun_estado(+Estado, +Tablero, -Causa, +PorDefecto)
% Cadena if-then-else: caido -> efecto; sospechoso -> posible efecto; otro -> el
% valor por defecto (falla propia si se conoce la luminaria, indeterminada si no).
causa_segun_estado(Estado, Tablero, Causa, PorDefecto) :-
    (   Estado = caido
    ->  Causa = efecto(Tablero)
    ;   Estado = sospechoso(_)
    ->  Causa = posible_efecto(Tablero)
    ;   Causa = PorDefecto
    ).

% circuitos_de(+Luminarias, -Circuitos)
% Circuitos distintos a los que pertenecen las luminarias, sin repetir.
circuitos_de(Luminarias, Circuitos) :-
    findall(Circuito,
            ( member(Luminaria, Luminarias),
              luminaria(Luminaria, _, Circuito)
            ),
            SinOrden),
    sort(SinOrden, Circuitos).

% camino(+Luminaria, -Camino)
% Camino desde el tablero hasta la luminaria: [Tablero, Circuito, Luminaria].
camino(Luminaria, [Tablero, Circuito, Luminaria]) :-
    luminaria(Luminaria, _, Circuito),
    circuito(Circuito, Tablero).
