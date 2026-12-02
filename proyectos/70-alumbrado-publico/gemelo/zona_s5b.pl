% Escenario de la situación 5: el día de las dos cuadrillas (después del incidente)
% Calles, colonia y folios son inventados. Las horas son horas desde el inicio del escenario.
% Mismo escenario, pero a media jornada: ya hubo reparaciones y la cuadrilla2 se quedó sin camión.
% Se prueba por separado de las zonas de las situaciones 1 a 4 (no se cargan juntos).

% Hechos que cambian durante el día (los tests o los eventos los modifican).
:- dynamic ahora/1, evento/3, tablero_restablecido/2, ubicacion_cuadrilla/2, cuadrilla/2.
ahora(205).

% rango(Variable, Minimo, Maximo): lo normal. Fuera del rango es «sin corriente».
rango(corriente, 1, 10).

% Parámetros de la situación 4 (se reutilizan): meta, esperar un día, tramo oscuro, pesos.
meta_atencion(72).
horas_por_dia(24).
tramo_oscuro_minimo(3).
bono_tramo(1).
peso(primaria, 3).
peso(cruce_peligroso, 2).
peso(clinica, 1).

% NUEVO (supuestos míos de la situación 5, como datos):
inicio_jornada(200).          % hora en que empieza el día de trabajo
jornada(480).                 % minutos de trabajo por cuadrilla
altura_limite(6).             % metros: más alto necesita canastilla
minutos_reparacion(baja, 25). % por luminaria
minutos_reparacion(alta, 40).
metros_por_minuto(50).        % traslado: 1 minuto por cada 50 metros
minutos_tablero(60).          % restablecer un tablero

% circuito(Circuito, Tablero)
circuito(c31, t31).
circuito(c32, t32).
circuito(c33, t33).

% luminaria(Luminaria, Calle, Circuito)
luminaria(l301, pinos, c31).
luminaria(l302, pinos, c31).
luminaria(l303, pinos, c31).
luminaria(l304, pinos, c31).
luminaria(l305, pinos, c31).
luminaria(l306, pinos, c31).
luminaria(l307, cedros, c32).
luminaria(l308, cedros, c32).
luminaria(l309, cedros, c32).
luminaria(l310, cedros, c32).
luminaria(l311, cedros, c32).
luminaria(l312, cedros, c32).
luminaria(l313, olmos, c32).
luminaria(l314, olmos, c32).
luminaria(l315, olmos, c32).
luminaria(l316, olmos, c32).
luminaria(l317, olmos, c32).
luminaria(l318, olmos, c32).
luminaria(l320, fresnos, c33).
luminaria(l321, fresnos, c33).
luminaria(l322, fresnos, c33).

% tramo(L1, L2): contiguas en la misma calle
tramo(l301, l302).
tramo(l302, l303).
tramo(l303, l304).
tramo(l304, l305).
tramo(l305, l306).
tramo(l307, l308).
tramo(l308, l309).
tramo(l309, l310).
tramo(l310, l311).
tramo(l311, l312).
tramo(l313, l314).
tramo(l314, l315).
tramo(l315, l316).
tramo(l316, l317).
tramo(l317, l318).
tramo(l320, l321).
tramo(l321, l322).

% altura(Luminaria, Metros): l309 es un poste alto, el resto no
altura(l301, 5).
altura(l302, 5).
altura(l303, 5).
altura(l304, 5).
altura(l305, 5).
altura(l306, 5).
altura(l307, 5).
altura(l308, 5).
altura(l309, 8).
altura(l310, 5).
altura(l311, 5).
altura(l312, 5).
altura(l313, 5).
altura(l314, 5).
altura(l315, 5).
altura(l316, 5).
altura(l317, 5).
altura(l318, 5).
altura(l320, 5).
altura(l321, 5).
altura(l322, 5).

% sitio(Luminaria, Tipo)
sitio(l309, primaria).
sitio(l322, clinica).

% distancia(A, B, Metros) entre los puntos de visita (la primera luminaria de cada lugar y el depósito).
% Vale en ambos sentidos. El depósito se llama «deposito».
distancia(deposito, l301, 500).
distancia(deposito, l309, 1000).
distancia(deposito, l314, 1500).
distancia(deposito, l320, 2000).
distancia(l301, l309, 600).
distancia(l301, l314, 1000).
distancia(l301, l320, 1500).
distancia(l309, l314, 500).
distancia(l309, l320, 1000).
distancia(l314, l320, 500).

% ubicacion_tablero(Tablero, Luminaria): dónde se restablece
ubicacion_tablero(t33, l320).

% Telemetría: todas tienen sensor. Última lectura de la hora 199 (las apagadas, con su racha).
% lectura(Luminaria, Variable, Valor, Hora)
lectura(l301, corriente, 0, 180).
lectura(l301, corriente, 0, 199).
lectura(l302, corriente, 0, 180).
lectura(l302, corriente, 0, 199).
lectura(l303, corriente, 5, 199).
lectura(l304, corriente, 5, 199).
lectura(l305, corriente, 5, 199).
lectura(l306, corriente, 5, 199).
lectura(l307, corriente, 5, 199).
lectura(l308, corriente, 5, 199).
lectura(l309, corriente, 0, 130).
lectura(l309, corriente, 0, 199).
lectura(l310, corriente, 5, 199).
lectura(l311, corriente, 5, 199).
lectura(l312, corriente, 5, 199).
lectura(l313, corriente, 5, 199).
lectura(l314, corriente, 0, 150).
lectura(l314, corriente, 0, 199).
lectura(l315, corriente, 0, 150).
lectura(l315, corriente, 0, 199).
lectura(l316, corriente, 0, 150).
lectura(l316, corriente, 0, 199).
lectura(l317, corriente, 5, 199).
lectura(l318, corriente, 5, 199).
lectura(l320, corriente, 0, 140).
lectura(l320, corriente, 0, 199).
lectura(l321, corriente, 0, 150).
lectura(l321, corriente, 0, 199).
lectura(l322, corriente, 0, 160).
lectura(l322, corriente, 0, 199).

% Lo que pasó entre la hora 200 y la 205:
lectura(l309, corriente, 5, 201).   % cuadrilla1 reparó l309
lectura(l301, corriente, 5, 203).   % cuadrilla1 reparó l301 y l302
lectura(l302, corriente, 5, 203).
evento(l309, reparada(cuadrilla1), 201).
evento(l301, reparada(cuadrilla1), 203).
evento(l302, reparada(cuadrilla1), 203).
tablero_restablecido(t33, 202).     % cuadrilla2 restableció el tablero t33
ubicacion_cuadrilla(cuadrilla1, l301).   % dónde quedó cuadrilla1

% cuadrilla(Cuadrilla, Estado)
cuadrilla(cuadrilla1, disponible).
cuadrilla(cuadrilla2, sin_camion).       % se quedó sin camión
