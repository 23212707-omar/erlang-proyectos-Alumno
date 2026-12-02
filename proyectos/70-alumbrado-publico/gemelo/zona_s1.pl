% Escenario de la situación 1: la calle Pinos, con cuatro luminarias.
% Calle, colonia y folios son inventados.
% Supuesto: las horas son horas desde el inicio del escenario.

% El «ahora» es un hecho, no el reloj del sistema.
ahora(14).

% luminaria(Luminaria, Calle, Circuito)
luminaria(l1, pinos, c1).
luminaria(l2, pinos, c1).
luminaria(l3, pinos, c1).
luminaria(l4, pinos, c1).

% circuito(Circuito, Tablero)
circuito(c1, tablero1).

% tramo(L1, L2): contiguas en la misma calle
tramo(l1, l2).
tramo(l2, l3).
tramo(l3, l4).

% NUEVO (supuesto mío, no viene del vocabulario base):
% referencia(Luminaria, Palabra): palabra clave del lugar que queda junto a la luminaria.
referencia(l1, pollos).
referencia(l2, primaria).
referencia(l3, cedros).
referencia(l4, cedros).

% NUEVO (supuesto mío): lugar(Palabra): lugares conocidos del mapa. Una palabra que no
% está aquí no cuenta como referencia. «puente» está en el mapa pero no queda junto a
% ninguna luminaria: por eso el reporte r3 no tiene candidata.
lugar(pollos).
lugar(primaria).
lugar(cedros).
lugar(puente).

% Telemetría: l1, l2 y l4 tienen sensor; l3 no.
% rango(Variable, Minimo, Maximo): lo normal; fuera del rango es «sin corriente».
rango(corriente, 1, 10).
% lectura(Luminaria, Variable, Valor, Hora)
lectura(l1, corriente, 0, 13).   % sin corriente
lectura(l2, corriente, 5, 13).   % con corriente
lectura(l4, corriente, 5, 13).   % con corriente

% reporte(Reporte, Direccion escrita por el ciudadano, Hora)
reporte(r1, "Pinos, junto a los pollos", 10).
reporte(r2, "Pinos, junto a los pollos", 13).
reporte(r3, "Pinos, junto al puente", 11).
reporte(r4, "Pinos esquina Cedros", 12).
reporte(r5, "Pinos", 12).
reporte(r6, "Pinos, junto a la primaria", 12).

% evento(Luminaria, Evento, Hora): aquí todavía no hay reparaciones.
:- dynamic evento/3.
