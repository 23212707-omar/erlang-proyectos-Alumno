% Reglas del gemelo, situación 1.
% Las escribimos juntas, una por una: primero en español, luego la prueba, luego la regla.

:- module(reglas, [veredicto/2, misma_falla/2, explicacion/2,
                   estado_circuito/2, tablero_sin_energia/1, apagada/2,
                   causa_reporte/2, camino/2,
                   cierre/3, cierre_dudoso/3, reincidencia/3, estado_cierre/3,
                   causa_reincidencia/2, revision/3,
                   apagada_desde/2, grupo_apagado/1, tramo_oscuro/1,
                   peso_grupo/2, antiguedad_grupo/2, margen_meta/2, vencida/1,
                   orden_atencion/1, desempate/4, decision/2,
                   si_espera/2, que_cambiaria/3, pospuesto/3,
                   calle_grupo/2, detalle_grupo/2, indicios_grupo/2,
                   explicacion_decision/1,
                   costo_visita/2, traslado/3, duracion_tarea/2, lugar_tarea/2,
                   tiempo_ruta/3, inicio_cuadrilla/2, capacidad/2,
                   obligatoria/1, requiere_tablero/2, depende/2, tareas_del_dia/1,
                   plan_valido/1, planes/1, plan_para/3, resultado_dia/1,
                   estado_luminaria/2, sitios_luminaria/2, referencias_luminaria/2,
                   calle_ordenada/3, mapa/1, ahora_actual/1]).

:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(aggregate)).

:- discontiguous veredicto/2, misma_falla/2, explicacion/2,
                 estado_circuito/2, tablero_sin_energia/1, apagada/2,
                 causa_reporte/2, camino/2,
                 cierre/3, cierre_dudoso/3, reincidencia/3, estado_cierre/3,
                 causa_reincidencia/2, revision/3,
                 apagada_desde/2, grupo_apagado/1, tramo_oscuro/1,
                 peso_grupo/2, antiguedad_grupo/2, margen_meta/2, vencida/1,
                 orden_atencion/1, desempate/4, decision/2,
                 si_espera/2, que_cambiaria/3, pospuesto/3,
                 costo_visita/2, traslado/3, duracion_tarea/2, lugar_tarea/2,
                 tiempo_ruta/3, inicio_cuadrilla/2, capacidad/2,
                 obligatoria/1, requiere_tablero/2, depende/2, tareas_del_dia/1,
                 plan_valido/1, planes/1, plan_para/3, resultado_dia/1.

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

% Situación 3: cierres dudosos y reincidencias.

% cierre(+Luminaria, ?Cuadrilla, ?Hora)
% Un cierre es un evento de reparación hecho por una cuadrilla.
cierre(Luminaria, Cuadrilla, Hora) :-
    evento(Luminaria, reparada(Cuadrilla), Hora).

% cierre_dudoso(+Luminaria, +Hora, -Fuerza)
% El cierre existe y todas las lecturas de corriente posteriores están fuera de
% rango. La fuerza depende de cuántas lecturas posteriores hay: dos o más son
% evidencia fuerte; exactamente una es débil. Sin lecturas posteriores, o con
% alguna dentro de rango, no es dudoso.
cierre_dudoso(Luminaria, Hora, Fuerza) :-
    cierre(Luminaria, _, Hora),
    findall(Valor,
            ( lectura(Luminaria, corriente, Valor, HoraLectura),
              HoraLectura > Hora
            ),
            Posteriores),
    Posteriores \== [],
    rango(corriente, Minimo, Maximo),
    \+ ( member(Valor, Posteriores),
         Valor >= Minimo,
         Valor =< Maximo
       ),
    length(Posteriores, Cuantas),
    (   Cuantas >= 2
    ->  Fuerza = fuerte
    ;   Fuerza = debil
    ).

% reincidencia(+Luminaria, +Hora, -Reporte)
% Reporte asignado a la luminaria, con hora posterior al cierre y a menos de la
% ventana de reincidencia. Puede haber más de un reporte reincidente.
reincidencia(Luminaria, Hora, Reporte) :-
    cierre(Luminaria, _, Hora),
    reporte(Reporte, _, HoraReporte),
    veredicto(Reporte, asignado(Luminaria)),
    HoraReporte > Hora,
    ventana(reincidencia, Ventana),
    HoraReporte - Hora < Ventana.

% lectura_en_rango_posterior(+Luminaria, +Hora)
% Hay al menos una lectura de corriente posterior al cierre dentro del rango.
lectura_en_rango_posterior(Luminaria, Hora) :-
    lectura(Luminaria, corriente, Valor, HoraLectura),
    HoraLectura > Hora,
    rango(corriente, Minimo, Maximo),
    Valor >= Minimo,
    Valor =< Maximo.

% estado_cierre(+Luminaria, +Hora, -Estado)
% Confirmado si alguna lectura posterior tiene corriente (gana sobre todo lo
% demás). Si no, contradicho cuando la evidencia es fuerte o hay reincidencia.
% En cualquier otro caso, sin_verificar. Una sola respuesta, sin cortes.
estado_cierre(Luminaria, Hora, Estado) :-
    once(cierre(Luminaria, _, Hora)),
    (   once(lectura_en_rango_posterior(Luminaria, Hora))
    ->  Estado = confirmado
    ;   (   once(cierre_dudoso(Luminaria, Hora, fuerte))
        ;   once(reincidencia(Luminaria, Hora, _))
        )
    ->  Estado = contradicho
    ;   Estado = sin_verificar
    ).

% causa_reincidencia(+Reporte, -Causa)
% El reporte está asignado a una luminaria y es reincidente de su cierre más
% reciente. La causa depende de cómo quedó ese cierre: falla nueva si la
% corriente volvió (confirmado), cierre dudoso fuerte o débil si las lecturas
% posteriores lo contradicen, y no_se_sabe en cualquier otro caso.
causa_reincidencia(Reporte, Causa) :-
    veredicto(Reporte, asignado(Luminaria)),
    findall(Hora, reincidencia(Luminaria, Hora, Reporte), Horas),
    Horas \== [],
    sort(0, @>=, Horas, [HoraCierre | _]),
    estado_cierre(Luminaria, HoraCierre, Estado),
    causa_segun_cierre(Estado, Luminaria, HoraCierre, Causa).

causa_segun_cierre(Estado, Luminaria, Hora, Causa) :-
    (   Estado = confirmado
    ->  Causa = falla_nueva
    ;   cierre_dudoso(Luminaria, Hora, fuerte)
    ->  Causa = cierre_dudoso
    ;   cierre_dudoso(Luminaria, Hora, debil)
    ->  Causa = cierre_dudoso_debil
    ;   Causa = no_se_sabe
    ).

% revision(+Luminaria, +Hora, -Resultado)
% Solo se revisa un cierre contradicho. Si el circuito está caído, el cierre se
% explica por el tablero; si solo es sospechoso, no exonera a la cuadrilla. En
% ese caso se listan los otros cierres cercanos de la misma cuadrilla que no
% estén confirmados, primero los contradichos y luego los sin verificar, por
% hora ascendente y, a igual hora, por luminaria.
revision(Luminaria, Hora, Resultado) :-
    once(cierre(Luminaria, Cuadrilla, Hora)),
    estado_cierre(Luminaria, Hora, contradicho),
    luminaria(Luminaria, _, Circuito),
    (   estado_circuito(Circuito, caido)
    ->  Resultado = explicado(circuito(Circuito))
    ;   ventana(revision, Ventana),
        findall(Rango-Hora2-Luminaria2-Estado,
                ( cierre(Luminaria2, Cuadrilla, Hora2),
                  ( Luminaria2 \== Luminaria ; Hora2 \== Hora ),
                  abs(Hora2 - Hora) =< Ventana,
                  estado_cierre(Luminaria2, Hora2, Estado),
                  Estado \== confirmado,
                  rango_revision(Estado, Rango)
                ),
                Claves),
        sort(Claves, ClavesOrdenadas),
        findall(cierre(Luminaria2, Hora2, Estado),
                member(_-Hora2-Luminaria2-Estado, ClavesOrdenadas),
                OtrosCierres),
        Resultado = revisar(OtrosCierres)
    ).

rango_revision(contradicho, 0).
rango_revision(sin_verificar, 1).

% Situación 4, paso A: desde cuándo está apagada, grupos y tramos oscuros.

% dentro_corriente(+Valor) / fuera_corriente(+Valor)
% La lectura está dentro o fuera del rango normal de corriente.
dentro_corriente(Valor) :-
    rango(corriente, Minimo, Maximo),
    Valor >= Minimo,
    Valor =< Maximo.

fuera_corriente(Valor) :-
    rango(corriente, Minimo, Maximo),
    \+ ( Valor >= Minimo, Valor =< Maximo ).

% apagada_desde(+Luminaria, -Hora)
% Hora de la primera lectura sin corriente de la racha actual: las lecturas fuera
% de rango posteriores a la última lectura dentro de rango; si nunca tuvo
% corriente, la primera lectura que exista. Falla si está encendida o no tiene
% sensor. Una sola respuesta.
apagada_desde(Luminaria, Hora) :-
    findall(H-V, lectura(Luminaria, corriente, V, H), Pares),
    Pares \== [],
    sort(0, @>=, Pares, [_-ValorUltimo|_]),
    fuera_corriente(ValorUltimo),
    findall(H, ( member(H-V, Pares), dentro_corriente(V) ), Dentro),
    (   Dentro = []
    ->  findall(H, ( member(H-V, Pares), fuera_corriente(V) ), Fuera)
    ;   sort(0, @>=, Dentro, [Frontera|_]),
        findall(H, ( member(H-V, Pares), fuera_corriente(V), H > Frontera ), Fuera)
    ),
    sort(Fuera, [Hora|_]).

% apagada_certeza(+Luminaria)
% La luminaria está apagada con certeza, sin duplicar por el nivel concreto.
apagada_certeza(Luminaria) :-
    once(apagada(Luminaria, certeza(_))).

% cierre_componente(+Actual, -Componente)
% Cierra por punto fijo la componente de apagadas con certeza conectadas por
% tramo/2 en cualquier sentido. El sort/2 evita ciclos y vecinos repetidos.
cierre_componente(Actual, Componente) :-
    findall(Vecino,
            ( member(A, Actual),
              ( tramo(A, Vecino) ; tramo(Vecino, A) ),
              apagada_certeza(Vecino)
            ),
            Vecinos),
    append(Actual, Vecinos, Todos),
    sort(Todos, Nuevo),
    (   Nuevo == Actual
    ->  Componente = Actual
    ;   cierre_componente(Nuevo, Componente)
    ).

% grupo_apagado(-Grupo)
% Grupo maximal de luminarias contiguas apagadas con certeza, como lista
% ordenada. Cada grupo se emite una sola vez: solo desde su luminaria mínima.
grupo_apagado(Grupo) :-
    setof(L, N^apagada(L, certeza(N)), Apagadas),
    member(Seed, Apagadas),
    cierre_componente([Seed], Grupo),
    Grupo = [Menor|_],
    Seed == Menor.

% tramo_oscuro(-Grupo)
% Grupo de apagadas contiguas cuya longitud alcanza el mínimo leído de los hechos.
tramo_oscuro(Grupo) :-
    grupo_apagado(Grupo),
    tramo_oscuro_minimo(Minimo),
    length(Grupo, Largo),
    Largo >= Minimo.

% peso_grupo(+Grupo, -Peso)
% Suma el peso de los sitios de las luminarias que están en el grupo y añade el
% bono de tramo si el grupo es un tramo oscuro.
peso_grupo(Grupo, Peso) :-
    findall(N, ( member(L, Grupo), sitio(L, Tipo), peso(Tipo, N) ), Pesos),
    sum_list(Pesos, Base),
    (   once(tramo_oscuro(Grupo))
    ->  bono_tramo(Bono),
        Peso is Base + Bono
    ;   Peso = Base
    ).

% antiguedad_grupo(+Grupo, -Antiguedad)
% Horas desde la falla más antigua del grupo hasta el ahora actual.
antiguedad_grupo(Grupo, Antiguedad) :-
    findall(H, ( member(L, Grupo), apagada_desde(L, H) ), Horas),
    Horas \== [],
    sort(Horas, [Menor|_]),
    ahora(Ahora),
    Antiguedad is Ahora - Menor.

% margen_meta(+Grupo, -Margen)
% Horas que faltan para cumplir la meta; negativo si ya pasó.
margen_meta(Grupo, Margen) :-
    meta_atencion(Meta),
    antiguedad_grupo(Grupo, Antiguedad),
    Margen is Meta - Antiguedad.

% vencida(+Grupo)
% La antigüedad del grupo supera estrictamente la meta de atención.
vencida(Grupo) :-
    meta_atencion(Meta),
    antiguedad_grupo(Grupo, Antiguedad),
    Antiguedad > Meta.

% Situación 4, paso C: orden de atención, desempate y decisión.

% clave_atencion(+Grupo, -Clave)
% Clave para sort/2: vencidas primero, luego mayor peso, luego mayor antigüedad
% y, por último, el orden estándar del propio grupo.
clave_atencion(Grupo, Clave) :-
    peso_grupo(Grupo, Peso),
    antiguedad_grupo(Grupo, Antiguedad),
    (   vencida(Grupo)
    ->  Vencida = 0
    ;   Vencida = 1
    ),
    NegPeso is -Peso,
    NegAntiguedad is -Antiguedad,
    Clave = [Vencida, NegPeso, NegAntiguedad, Grupo].

% orden_atencion(-Orden)
% Todos los grupos apagados ordenados por prioridad de atención.
orden_atencion(Orden) :-
    findall(Grupo, grupo_apagado(Grupo), Grupos),
    findall(Clave-Grupo,
            ( member(Grupo, Grupos),
              clave_atencion(Grupo, Clave)
            ),
            Claves),
    sort(Claves, ClavesOrdenadas),
    findall(Grupo, member(Clave-Grupo, ClavesOrdenadas), Orden).

% desempate(+A, +B, -Ganador, -Regla)
% Decide entre dos grupos de forma simétrica, según vencimiento, peso, antigüedad
% y, como último recurso, el orden estándar.
desempate(A, B, Ganador, Regla) :-
    (   vencida(A)
    ->  VencidaA = 0
    ;   VencidaA = 1
    ),
    (   vencida(B)
    ->  VencidaB = 0
    ;   VencidaB = 1
    ),
    peso_grupo(A, PesoA),
    peso_grupo(B, PesoB),
    antiguedad_grupo(A, AntiguedadA),
    antiguedad_grupo(B, AntiguedadB),
    (   VencidaA =:= 0, VencidaB =:= 1
    ->  Ganador = A, Regla = ya_vencida
    ;   VencidaB =:= 0, VencidaA =:= 1
    ->  Ganador = B, Regla = ya_vencida
    ;   PesoA > PesoB
    ->  Ganador = A, Regla = mayor_peso
    ;   PesoB > PesoA
    ->  Ganador = B, Regla = mayor_peso
    ;   AntiguedadA > AntiguedadB
    ->  Ganador = A, Regla = mas_antigua
    ;   AntiguedadB > AntiguedadA
    ->  Ganador = B, Regla = mas_antigua
    ;   A @< B
    ->  Ganador = A, Regla = empate_total
    ;   Ganador = B, Regla = empate_total
    ).

% decision(-atender(Grupo), -Regla)
% Atiende el primero del orden y explica la regla que lo separó del segundo; si
% solo hay un grupo, la regla es unica.
decision(atender(Grupo), Regla) :-
    orden_atencion(Orden),
    Orden = [Grupo|Resto],
    (   Resto = [Segundo|_]
    ->  desempate(Grupo, Segundo, _, Regla)
    ;   Regla = unica
    ).

% Situación 4, paso D: espera un día y cambios para atender a los pospuestos.

% si_espera(+Grupo, -Resultado)
% Qué pasa con la meta si el grupo espera horas_por_dia horas. Una holgura no
% negativa cumple la meta; si es negativa, el exceso es su valor absoluto.
si_espera(Grupo, Resultado) :-
    horas_por_dia(Horas),
    margen_meta(Grupo, Margen),
    Holgura is Margen - Horas,
    (   Holgura >= 0
    ->  Resultado = cumple_meta(Holgura)
    ;   Exceso is -Holgura,
        Resultado = incumple_meta(Exceso)
    ).

% cambios_segun_regla(+Regla, +Ganador, -Alternativas)
% Alternativas que harían ganar a un pospuesto, además de la capacidad extra.
cambios_segun_regla(mayor_peso, Ganador, [peso_mayor_que(Peso)]) :-
    peso_grupo(Ganador, Peso).
cambios_segun_regla(mas_antigua, Ganador, [antiguedad_mayor_que(Antiguedad)]) :-
    antiguedad_grupo(Ganador, Antiguedad).
cambios_segun_regla(ya_vencida, Ganador, [vencida_y_peso_mayor_que(Peso)]) :-
    peso_grupo(Ganador, Peso).
cambios_segun_regla(empate_total, _, []).

% que_cambiaria(+Ganador, +Grupo, -Cambios)
% Qué tendría que cambiar para atender también a Grupo, que perdió contra
% Ganador. Falla si el desempate no lo gana Ganador.
que_cambiaria(Ganador, Grupo, Cambios) :-
    desempate(Ganador, Grupo, Gan, Regla),
    Gan == Ganador,
    cambios_segun_regla(Regla, Ganador, Alternativas),
    Cambios = [capacidad_extra(1)|Alternativas].

% pospuesto(-Grupo, -SiEspera, -Cambios)
% Cada grupo del orden de atención distinto del atendido, en ese orden, con su
% pronóstico de espera y lo que haría falta para atenderlo también.
pospuesto(Grupo, SiEspera, Cambios) :-
    decision(atender(Atendido), _),
    orden_atencion(Orden),
    member(Grupo, Orden),
    Grupo \== Atendido,
    si_espera(Grupo, SiEspera),
    que_cambiaria(Atendido, Grupo, Cambios).

% Situación 4, paso E: explicación estructurada de la decisión.

% calle_grupo(+Grupo, -Calle)
% Calle del grupo: la de su primera luminaria (un grupo es contiguo, así que
% todas sus luminarias están en la misma calle).
calle_grupo([Luminaria|_Resto], Calle) :-
    luminaria(Luminaria, Calle, _Circuito).

% booleano(:Meta, -Valor)
% true si Meta tiene al menos una solución; false si no tiene ninguna.
booleano(Meta, Valor) :-
    aggregate_all(count, Meta, Veces),
    Alguna is min(Veces, 1),
    valor_booleano(Alguna, Valor).

valor_booleano(0, false).
valor_booleano(1, true).

% detalle_grupo(+Grupo, -Detalle)
% Datos de un grupo apagado para decidir y explicar:
% grupo(Grupo, Calle, Peso, Antiguedad, Margen, Vencida, TramoOscuro).
detalle_grupo(Grupo, grupo(Grupo, Calle, Peso, Antiguedad, Margen, Vencida, Tramo)) :-
    calle_grupo(Grupo, Calle),
    peso_grupo(Grupo, Peso),
    antiguedad_grupo(Grupo, Antiguedad),
    margen_meta(Grupo, Margen),
    booleano(vencida(Grupo), Vencida),
    booleano(tramo_oscuro(Grupo), Tramo).

% indicios_grupo(+Grupo, -Indicios)
% Lo que da peso al grupo: el bono de tramo oscuro, si lo es, y los sitios
% sensibles de sus luminarias, en el orden del grupo.
indicios_grupo(Grupo, Indicios) :-
    findall(indicio(tramo_oscuro, Grupo), tramo_oscuro(Grupo), Tramo),
    findall(indicio(sitio, Luminaria, Sitio),
            ( member(Luminaria, Grupo),
              sitios_luminaria(Luminaria, Sitios),
              member(Sitio, Sitios)
            ),
            DeSitios),
    append(Tramo, DeSitios, Indicios).

% explicacion_decision(-Explicacion)
% explicacion(Regla, Meta, comparacion(Ganador, Segundo), Indicios): la regla que
% separó al atendido del segundo del orden, la meta de atención, el detalle de
% ambos (Segundo = none si solo hay un grupo) y los indicios de los dos.
explicacion_decision(explicacion(Regla, Meta, comparacion(Ganador, Segundo), Indicios)) :-
    decision(atender(GrupoGanador), Regla),
    orden_atencion([GrupoGanador|Resto]),
    detalle_grupo(GrupoGanador, Ganador),
    indicios_grupo(GrupoGanador, IndiciosGanador),
    segundo_del_orden(Resto, Segundo, IndiciosSegundo),
    append(IndiciosGanador, IndiciosSegundo, Indicios),
    meta_atencion(Meta).

% segundo_del_orden(+Resto, -Detalle, -Indicios)
segundo_del_orden([], none, []).
segundo_del_orden([Grupo|_Otros], Detalle, Indicios) :-
    detalle_grupo(Grupo, Detalle),
    indicios_grupo(Grupo, Indicios).

% Situación 5, paso A: costo de una visita, traslados, tareas, rutas y capacidad.

% tipo_reparacion(+Luminaria, -Tipo)
% Alta si su altura supera el límite (necesita canastilla); baja en cualquier otro caso.
tipo_reparacion(Luminaria, Tipo) :-
    altura_limite(Limite),
    (   altura(Luminaria, Altura),
        Altura > Limite
    ->  Tipo = alta
    ;   Tipo = baja
    ).

% costo_visita(+Grupo, -Minutos)
% Suma los minutos de reparación de cada luminaria del grupo según su tipo.
costo_visita(Grupo, Minutos) :-
    findall(Min,
            ( member(Luminaria, Grupo),
              tipo_reparacion(Luminaria, Tipo),
              minutos_reparacion(Tipo, Min)
            ),
            MinutosPorLuminaria),
    sum_list(MinutosPorLuminaria, Minutos).

% traslado(+A, +B, -Minutos)
% Minutos de viaje entre dos lugares, en cualquier sentido, redondeando hacia arriba.
traslado(A, B, Minutos) :-
    (   A == B
    ->  Minutos = 0
    ;   metros_por_minuto(PorMinuto),
        once(( distancia(A, B, Metros) ; distancia(B, A, Metros) )),
        Minutos is (Metros + PorMinuto - 1) // PorMinuto
    ).

% duracion_tarea(+Tarea, -Minutos)
% Una visita cuesta lo que sus luminarias; un tablero, lo que tarda restablecerse.
duracion_tarea(visita(Grupo), Minutos) :-
    costo_visita(Grupo, Minutos).
duracion_tarea(tablero(_), Minutos) :-
    minutos_tablero(Minutos).

% lugar_tarea(+Tarea, -Lugar)
% La visita ocurre en su primera luminaria (el grupo viene ordenado); el tablero, donde está.
lugar_tarea(visita([Luminaria|_]), Luminaria).
lugar_tarea(tablero(Tablero), Lugar) :-
    ubicacion_tablero(Tablero, Lugar).

% tiempo_ruta(+Desde, +Tareas, -Minutos)
% Recorre las tareas en orden sumando traslado desde el lugar anterior y trabajo.
tiempo_ruta(Desde, Tareas, Minutos) :-
    tiempo_ruta(Desde, Tareas, 0, Minutos).

tiempo_ruta(_, [], Acumulado, Acumulado).
tiempo_ruta(Anterior, [Tarea|Resto], Acumulado, Minutos) :-
    lugar_tarea(Tarea, Lugar),
    traslado(Anterior, Lugar, Traslado),
    duracion_tarea(Tarea, Duracion),
    Acumulado2 is Acumulado + Traslado + Duracion,
    tiempo_ruta(Lugar, Resto, Acumulado2, Minutos).

% inicio_cuadrilla(+Cuadrilla, -Lugar)
% El lugar donde quedó la cuadrilla; si no consta, el depósito.
inicio_cuadrilla(Cuadrilla, Lugar) :-
    (   once(ubicacion_cuadrilla(Cuadrilla, Donde))
    ->  Lugar = Donde
    ;   Lugar = deposito
    ).

% capacidad(+Cuadrilla, -Minutos)
% Lo que le queda de jornada; sin camión no puede trabajar.
capacidad(Cuadrilla, Minutos) :-
    once(cuadrilla(Cuadrilla, Estado)),
    (   Estado = disponible
    ->  jornada(Jornada),
        inicio_jornada(Inicio),
        ahora(Ahora),
        Restante is Jornada - (Ahora - Inicio) * 60,
        (   Restante < 0
        ->  Minutos = 0
        ;   Minutos = Restante
        )
    ;   Estado = sin_camion
    ->  Minutos = 0
    ).

% Situación 5, paso B: tareas obligatorias, dependencias y agenda del día.

% obligatoria(?Grupo)
% Grupo apagado que, si espera un día, incumple su meta de atención.
obligatoria(Grupo) :-
    (   nonvar(Grupo)
    ->  once(( grupo_apagado(Grupo),
               si_espera(Grupo, incumple_meta(_)) ))
    ;   grupo_apagado(Grupo),
        si_espera(Grupo, incumple_meta(_))
    ).

% requiere_tablero(+Grupo, -Tablero)
% Tablero sin energía del que depende alguna luminaria del grupo y que aún no se restableció.
requiere_tablero(Grupo, Tablero) :-
    (   var(Grupo)
    ->  grupo_apagado(Grupo),
        requiere_tablero(Grupo, Tablero)
    ;   setof(T,
              L^Circuito^Hora^(
                  member(L, Grupo),
                  luminaria(L, _, Circuito),
                  circuito(Circuito, T),
                  tablero_sin_energia(T),
                  \+ tablero_restablecido(T, Hora)
              ),
              Tableros),
        member(Tablero, Tableros)
    ).

% depende(+Tarea1, -Tarea2)
% Una visita depende del tablero que hay que restablecer antes de atender su circuito.
depende(visita(Grupo), tablero(Tablero)) :-
    requiere_tablero(Grupo, Tablero).

% tarea_del_dia(-Tarea)
% Las visitas obligatorias y los tableros que alguna de ellas necesita.
tarea_del_dia(visita(Grupo)) :-
    obligatoria(Grupo).
tarea_del_dia(tablero(Tablero)) :-
    obligatoria(Grupo),
    requiere_tablero(Grupo, Tablero).

% tareas_del_dia(-Tareas)
% Lista ordenada y sin repetidos de las tareas del día.
tareas_del_dia(Tareas) :-
    findall(Tarea, tarea_del_dia(Tarea), SinOrden),
    sort(SinOrden, Tareas).

% Situación 5, paso C: planes válidos del día.

% reparto_tamanos(+Total, +Cuadrillas, -Tamanos)
% Composiciones no negativas de Total en Cuadrillas partes.
reparto_tamanos(0, 0, []).
reparto_tamanos(Total, Cuadrillas, [Tamano|Resto]) :-
    Cuadrillas > 0,
    Cuadrillas2 is Cuadrillas - 1,
    between(0, Total, Tamano),
    Total2 is Total - Tamano,
    reparto_tamanos(Total2, Cuadrillas2, Resto).

% partir_en_rutas(+Tamanos, +Tareas, -Rutas)
% Parte una permutación de tareas en rutas consecutivas del tamaño indicado.
partir_en_rutas([], [], []).
partir_en_rutas([Tamano|Tamanos], Tareas, [Ruta|Rutas]) :-
    length(Ruta, Tamano),
    append(Ruta, Resto, Tareas),
    partir_en_rutas(Tamanos, Resto, Rutas).

% unir_rutas(+Cuadrillas, +Rutas, -Plan)
% Asigna cada ruta a su cuadrilla y descarta las que no caben en su capacidad.
unir_rutas([], [], []).
unir_rutas([Cuadrilla-Capacidad-Inicio|Cuadrillas], [Ruta|Rutas],
           [ruta(Cuadrilla, Ruta)|Plan]) :-
    tiempo_ruta(Inicio, Ruta, Minutos),
    Minutos =< Capacidad,
    unir_rutas(Cuadrillas, Rutas, Plan).

% tarea_en_plan(+Tarea, +Plan)
tarea_en_plan(Tarea, Plan) :-
    member(ruta(_, Tareas), Plan),
    memberchk(Tarea, Tareas).

% ruta_de_tarea(+Tarea, +Plan, -Ruta)
ruta_de_tarea(Tarea, Plan, Ruta) :-
    member(ruta(_, Tareas), Plan),
    memberchk(Tarea, Tareas),
    Ruta = Tareas.

% antes_en_ruta(+Antes, +Despues, +Ruta)
antes_en_ruta(Antes, Despues, Ruta) :-
    nth0(I, Ruta, Antes),
    nth0(J, Ruta, Despues),
    I < J.

% dependencias_cumplidas(+Plan)
% Cada dependencia presente en el plan comparte ruta y el tablero va primero.
dependencias_cumplidas(Plan) :-
    forall(
        (   depende(visita(Grupo), tablero(Tablero)),
            tarea_en_plan(visita(Grupo), Plan),
            tarea_en_plan(tablero(Tablero), Plan)
        ),
        (   ruta_de_tarea(visita(Grupo), Plan, RutaVisita),
            ruta_de_tarea(tablero(Tablero), Plan, RutaTablero),
            RutaVisita == RutaTablero,
            antes_en_ruta(tablero(Tablero), visita(Grupo), RutaVisita)
        )
    ).

% plan_para(+Tareas, +Cuadrillas, -Plan)
% Genera por backtracking los planes que cubren las tareas, caben y respetan dependencias.
plan_para(Tareas, Cuadrillas, Plan) :-
    length(Tareas, NumTareas),
    length(Cuadrillas, NumCuadrillas),
    reparto_tamanos(NumTareas, NumCuadrillas, Tamanos),
    permutation(Tareas, Permutacion),
    partir_en_rutas(Tamanos, Permutacion, Rutas),
    unir_rutas(Cuadrillas, Rutas, Plan),
    dependencias_cumplidas(Plan).

% cuadrillas_disponibles(-Cuadrillas)
% Cuadrillas con camión, como C-Capacidad-Inicio, en el orden de los hechos.
cuadrillas_disponibles(Cuadrillas) :-
    findall(C-Capacidad-Inicio,
            ( cuadrilla(C, disponible),
              capacidad(C, Capacidad),
              inicio_cuadrilla(C, Inicio)
            ),
            Cuadrillas).

% plan_valido(-Plan)
% Un plan para las tareas del día y las cuadrillas disponibles, en orden de hechos.
plan_valido(Plan) :-
    tareas_del_dia(Tareas),
    cuadrillas_disponibles(Cuadrillas),
    plan_para(Tareas, Cuadrillas, Plan).

% planes(-Planes)
% Todos los planes válidos del día.
planes(Planes) :-
    findall(Plan, plan_valido(Plan), Planes).

% Situación 5, paso D: resultado del día, con plan o con atención parcial.

% visitas_obligatorias_ordenadas(-Visitas)
% Visitas de los grupos obligatorios, en el orden de atención de la situación 4.
visitas_obligatorias_ordenadas(Visitas) :-
    orden_atencion(Orden),
    include(obligatoria, Orden, Obligatorios),
    findall(visita(Grupo), member(Grupo, Obligatorios), Visitas).

% tareas_de_visitas(+Visitas, -Tareas)
% Visitas más los tableros que necesitan, ordenadas y sin repetidos.
tareas_de_visitas(Visitas, Tareas) :-
    findall(Tarea,
            ( member(visita(Grupo), Visitas),
              (   Tarea = visita(Grupo)
              ;   requiere_tablero(Grupo, Tablero),
                  Tarea = tablero(Tablero)
              )
            ),
            SinOrden),
    sort(SinOrden, Tareas).

% prefijo_mas_largo(+Visitas, -Prefijo, -Plan)
% Prefijo más largo que admite un plan con las cuadrillas reales y su primer plan.
prefijo_mas_largo(Visitas, Prefijo, Plan) :-
    length(Visitas, LargoMaximo),
    prefijo_largo_elegido(LargoMaximo, Visitas, Largo),
    length(Prefijo, Largo),
    append(Prefijo, _, Visitas),
    tareas_de_visitas(Prefijo, Tareas),
    cuadrillas_disponibles(Cuadrillas),
    once(plan_para(Tareas, Cuadrillas, Plan)).

prefijo_largo_elegido(Largo, Visitas, Elegido) :-
    (   prefijo_admite_plan(Largo, Visitas)
    ->  Elegido = Largo
    ;   Largo > 0,
        Largo2 is Largo - 1,
        prefijo_largo_elegido(Largo2, Visitas, Elegido)
    ).

prefijo_admite_plan(Largo, Visitas) :-
    length(Prefijo, Largo),
    append(Prefijo, _, Visitas),
    tareas_de_visitas(Prefijo, Tareas),
    cuadrillas_disponibles(Cuadrillas),
    once(plan_para(Tareas, Cuadrillas, _Plan)).

% capacidad_si_disponible(-Minutos)
% La capacidad que tendría una cuadrilla si tuviera camión, con la fórmula de disponible.
capacidad_si_disponible(Minutos) :-
    jornada(Jornada),
    inicio_jornada(Inicio),
    ahora(Ahora),
    Restante is Jornada - (Ahora - Inicio) * 60,
    (   Restante < 0
    ->  Minutos = 0
    ;   Minutos = Restante
    ).

% asignar_rutas(+Cuadrillas, +Rutas, -Plan)
% Asigna cada ruta a su cuadrilla sin exigir que quepa en su capacidad.
asignar_rutas([], [], []).
asignar_rutas([Cuadrilla-_Capacidad-_Inicio|Cuadrillas], [Ruta|Rutas],
              [ruta(Cuadrilla, Ruta)|Plan]) :-
    asignar_rutas(Cuadrillas, Rutas, Plan).

% excesos_rutas(+Cuadrillas, +Rutas, -Excesos)
% Exceso de tiempo de cada ruta sobre la capacidad de su cuadrilla.
excesos_rutas([], [], []).
excesos_rutas([_Cuadrilla-Capacidad-Inicio|Cuadrillas], [Ruta|Rutas],
              [Exceso|Excesos]) :-
    tiempo_ruta(Inicio, Ruta, Minutos),
    Exceso is Minutos - Capacidad,
    excesos_rutas(Cuadrillas, Rutas, Excesos).

% plan_exceso(+Tareas, +Cuadrillas, -Exceso)
% Un reparto y orden posible (con dependencias cumplidas) y su máximo exceso de tiempo.
plan_exceso(Tareas, Cuadrillas, Exceso) :-
    length(Tareas, NumTareas),
    length(Cuadrillas, NumCuadrillas),
    reparto_tamanos(NumTareas, NumCuadrillas, Tamanos),
    permutation(Tareas, Permutacion),
    partir_en_rutas(Tamanos, Permutacion, Rutas),
    asignar_rutas(Cuadrillas, Rutas, Plan),
    dependencias_cumplidas(Plan),
    excesos_rutas(Cuadrillas, Rutas, Excesos),
    max_list(Excesos, Exceso).

% minutos_extra(+Tareas, +Cuadrillas, -N)
% Mínimo, sobre todos los repartos y órdenes, del máximo exceso entre las cuadrillas.
minutos_extra(Tareas, Cuadrillas, N) :-
    findall(Exceso, plan_exceso(Tareas, Cuadrillas, Exceso), Excesos),
    Excesos \== [],
    min_list(Excesos, N).

% resuelve_con_camion(+Tareas, +Cuadrillas, +Cuadrilla)
% Supone disponible a Cuadrilla y comprueba si ya hay plan para todas las tareas.
resuelve_con_camion(Tareas, Cuadrillas, Cuadrilla) :-
    capacidad_si_disponible(Capacidad),
    inicio_cuadrilla(Cuadrilla, Inicio),
    append(Cuadrillas, [Cuadrilla-Capacidad-Inicio], Aumentadas),
    once(plan_para(Tareas, Aumentadas, _Plan)).

% falta(+Tareas, +Cuadrillas, -Falta)
% Alternativas que bastarían para que hubiera plan con todas las tareas del día.
falta(Tareas, Cuadrillas, Falta) :-
    findall(minutos(N),
            ( minutos_extra(Tareas, Cuadrillas, N), N > 0 ),
            Minutos),
    findall(camion(Cuadrilla),
            ( cuadrilla(Cuadrilla, sin_camion),
              resuelve_con_camion(Tareas, Cuadrillas, Cuadrilla)
            ),
            Camiones),
    append(Minutos, Camiones, Falta).

% resultado_dia(-Resultado)
% Plan completo si existe; si no, el mayor avance posible, las visitas que no caben y lo que falta.
resultado_dia(Resultado) :-
    planes(Planes),
    (   Planes == []
    ->  visitas_obligatorias_ordenadas(Visitas),
        once(prefijo_mas_largo(Visitas, Prefijo, Plan)),
        append(Prefijo, NoCaben, Visitas),
        tareas_del_dia(Tareas),
        cuadrillas_disponibles(Cuadrillas),
        falta(Tareas, Cuadrillas, Falta),
        Resultado = sin_plan(Plan, NoCaben, Falta)
    ;   Resultado = plan(Planes)
    ).

% ahora_actual(-N)
% Valor del hecho ahora/1 de la zona cargada. Si no existiera, devuelve none.
ahora_actual(N) :-
    (   ahora(Actual)
    ->  N = Actual
    ;   N = none
    ).

% estado_luminaria(+Luminaria, -Estado)
% Estado para el mapa, derivado de las reglas existentes. No añade lógica nueva
% sobre apagada/2 ni sobre la telemetría.
estado_luminaria(Luminaria, Estado) :-
    (   apagada(Luminaria, certeza(_))
    ->  Estado = apagada_certeza
    ;   apagada(Luminaria, probable(_))
    ->  Estado = apagada_probable
    ;   estado_telemetria(Luminaria, con_corriente)
    ->  Estado = encendida
    ;   Estado = se_desconoce
    ).

% sitios_luminaria(+Luminaria, -Sitios)
% Tipos de sitio sensible declarados junto a la luminaria. Lista vacía si la zona
% no tiene el predicado sitio/2.
sitios_luminaria(Luminaria, Sitios) :-
    (   current_predicate(sitio/2)
    ->  findall(Sitio, sitio(Luminaria, Sitio), SinOrden),
        sort(SinOrden, Sitios)
    ;   Sitios = []
    ).

% referencias_luminaria(+Luminaria, -Referencias)
% Palabras de referencia declaradas junto a la luminaria. Lista vacía si la zona
% no tiene el predicado referencia/2.
referencias_luminaria(Luminaria, Referencias) :-
    (   current_predicate(referencia/2)
    ->  findall(Referencia, referencia(Luminaria, Referencia), SinOrden),
        sort(SinOrden, Referencias)
    ;   Referencias = []
    ).

% calle_ordenada(+Calle, -Luminarias, -TipoOrden)
% Luminarias de la calle en orden de contigüidad si hay tramo/2; si no, en el
% orden en que aparecen en luminaria/3.
calle_ordenada(Calle, Luminarias, TipoOrden) :-
    findall(Luminaria, luminaria(Luminaria, Calle, _Circuito), Declaradas),
    (   current_predicate(tramo/2),
        tiene_tramo_en_calle(Declaradas)
    ->  TipoOrden = contiguidad,
        encadenar_tramos(Declaradas, Luminarias)
    ;   TipoOrden = declaracion,
        Luminarias = Declaradas
    ).

tiene_tramo_en_calle(Declaradas) :-
    (   member(A, Declaradas),
        (   tramo(A, B)
        ;   tramo(B, A)
        ),
        member(B, Declaradas)
    ->  true
    ;   fail
    ).

% encadenar_tramos(+Declaradas, -Ordenadas)
% Recorre cada componente empezando por una luminaria sin predecesor. Si no hay
% predecesor posible (ciclo), empieza por la primera declarada. Las luminarias de
% componentes desconectadas se añaden al final, también en orden de declaración.
encadenar_tramos(Declaradas, Ordenadas) :-
    empezar_cadena(Declaradas, Inicio, Resto),
    recorrer_cadena(Inicio, Resto, Ordenadas).

empezar_cadena(Declaradas, Inicio, Resto) :-
    (   (   member(Candidata, Declaradas),
            \+ tiene_predecesor(Candidata, Declaradas)
        )
    ->  Inicio = Candidata
    ;   Declaradas = [Inicio|_]
    ),
    select(Inicio, Declaradas, Resto).

tiene_predecesor(Luminaria, Declaradas) :-
    member(Anterior, Declaradas),
    tramo(Anterior, Luminaria).

recorrer_cadena(Luminaria, Resto, [Luminaria|Ordenadas]) :-
    (   siguiente_tramo(Luminaria, Resto, Siguiente)
    ->  select(Siguiente, Resto, Resto2),
        recorrer_cadena(Siguiente, Resto2, Ordenadas)
    ;   Resto == []
    ->  Ordenadas = []
    ;   empezar_cadena(Resto, Siguiente, Resto2),
        recorrer_cadena(Siguiente, Resto2, Ordenadas)
    ).

siguiente_tramo(Luminaria, Resto, Siguiente) :-
    tramo(Luminaria, Siguiente),
    member(Siguiente, Resto).

% mapa(-Calles)
% Calles en orden de aparición. Cada calle lleva su tipo de orden y sus
% luminarias con los datos que el servidor serializará.
mapa(Calles) :-
    findall(Calle, luminaria(_Luminaria, Calle, _Circuito), Repetidas),
    unicos_en_orden(Repetidas, Nombres),
    maplist(calle_del_mapa, Nombres, Calles).

calle_del_mapa(Calle, calle(Calle, TipoOrden, Luminarias)) :-
    calle_ordenada(Calle, Ordenadas, TipoOrden),
    maplist(luminaria_del_mapa(Calle), Ordenadas, Luminarias).

luminaria_del_mapa(Calle, Luminaria,
                   mapa_luminaria(Luminaria, Calle, Circuito, Tablero,
                                  Altura, Sitios, Referencias, Estado)) :-
    luminaria(Luminaria, Calle, Circuito),
    (   current_predicate(circuito/2),
        circuito(Circuito, Tablero0)
    ->  Tablero = Tablero0
    ;   Tablero = desconocido
    ),
    (   current_predicate(altura/2),
        altura(Luminaria, Altura0)
    ->  Altura = Altura0
    ;   Altura = none
    ),
    sitios_luminaria(Luminaria, Sitios),
    referencias_luminaria(Luminaria, Referencias),
    estado_luminaria(Luminaria, Estado).

unicos_en_orden([], []).
unicos_en_orden([X|Xs], [X|Ys]) :-
    exclude(==(X), Xs, Resto),
    unicos_en_orden(Resto, Ys).
