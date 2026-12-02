% Escenario de la situación 3: «Ya la reparamos» (cierres dudosos y reincidencias).
% Calles, colonia y folios son inventados. Las horas son horas desde el inicio del escenario.
% Se prueba por separado de zona_s1.pl y zona_s2.pl (no se cargan juntos).

ahora(220).

% rango(Variable, Minimo, Maximo): lo normal. Fuera del rango es «sin corriente».
rango(corriente, 1, 10).

% NUEVO (supuesto mío): ventana(Cual, Horas), los plazos como datos y no escondidos en las reglas.
%   reincidencia: un reporte a menos de 168 horas (una semana) del cierre es reincidencia.
%   revision: se revisan los cierres de la cuadrilla hechos a 24 horas o menos del cierre dudoso.
ventana(reincidencia, 168).
ventana(revision, 24).

% circuito(Circuito, Tablero)
circuito(c7,  t7).
circuito(c8,  t8).
circuito(c9,  t9).
circuito(c10, t10).
circuito(c11, t11).
circuito(c12, t12).
circuito(c13, t13).

% luminaria(Luminaria, Calle, Circuito)
% Pinos / c7: con energía (l34 y l35 tienen corriente). l30 es el caso «misma falla».
luminaria(l30, pinos, c7).
luminaria(l32, pinos, c7).
luminaria(l33, pinos, c7).
luminaria(l34, pinos, c7).
luminaria(l35, pinos, c7).
luminaria(l45, pinos, c7).
% Olmos / c9: l31 es el caso «falla nueva».
luminaria(l31, olmos, c9).
% Fresnos / c8: circuito caído; el cierre dudoso de l50 se explica por el tablero.
luminaria(l50, fresnos, c8).
luminaria(l51, fresnos, c8).
luminaria(l52, fresnos, c8).
% Robles / c10: cierres de la cuadrilla 1 (uno confirmado, uno antiguo, uno sin verificar).
luminaria(l40, robles, c10).
luminaria(l41, robles, c10).
luminaria(l42, robles, c10).
% Cedros: cada una en su circuito, con un solo sensor.
luminaria(l38, cedros, c11).
luminaria(l39, cedros, c12).
luminaria(l46, cedros, c13).

% NUEVO (supuestos como en la situación 1): referencia/2 y lugar/1.
referencia(l30, panaderia).
referencia(l31, tortilleria).
referencia(l32, ferreteria).
referencia(l33, taller).
referencia(l45, escuela).
referencia(l42, lavanderia).
referencia(l46, parque).

lugar(panaderia).
lugar(tortilleria).
lugar(ferreteria).
lugar(taller).
lugar(escuela).
lugar(lavanderia).
lugar(parque).

% Telemetría. Con sensor: l30, l31, l34, l35, l38, l39, l41, l46, l50, l51. Sin sensor: el resto.
% lectura(Luminaria, Variable, Valor, Hora)
lectura(l30, corriente, 0, 101).   % después del cierre (hora 100): sigue sin corriente
lectura(l30, corriente, 0, 130).
lectura(l30, corriente, 0, 170).
lectura(l31, corriente, 5, 101).   % después del cierre (hora 100): volvió la corriente
lectura(l31, corriente, 5, 130).
lectura(l31, corriente, 5, 170).
lectura(l31, corriente, 0, 215).   % y luego se apagó otra vez
lectura(l34, corriente, 5, 215).
lectura(l35, corriente, 5, 215).
lectura(l41, corriente, 5, 110).   % cierre de la hora 102 confirmado
lectura(l50, corriente, 0, 101).
lectura(l50, corriente, 0, 150).
lectura(l51, corriente, 0, 120).
lectura(l38, corriente, 0, 61).
lectura(l38, corriente, 0, 62).
lectura(l39, corriente, 0, 63).    % una sola lectura después del cierre: evidencia débil
lectura(l46, corriente, 0, 191).   % una sola lectura después del cierre: evidencia débil

% reporte(Reporte, Direccion escrita por el ciudadano, Hora)
reporte(rp0, "Pinos, junto a la ferreteria", 90).    % ANTES del cierre de l32: no es reincidencia
reporte(rp3, "Pinos, junto al taller", 150).         % l33, sin sensor, 49 horas después del cierre
reporte(rp5, "Pinos, junto a la escuela", 200).      % l45, nunca se cerró
reporte(rp6, "Robles, junto a la lavanderia", 198).  % l42: justo 168 horas después del cierre
reporte(rp7, "Cedros, junto al parque", 215).        % l46: reincidencia con evidencia débil
reporte(rp1, "Pinos, junto a la panaderia", 220).    % l30
reporte(rp2, "Olmos, junto a la tortilleria", 220).  % l31

% cuadrilla(Cuadrilla, Estado)
cuadrilla(cuadrilla1, disponible).
cuadrilla(cuadrilla2, disponible).
cuadrilla(cuadrilla3, disponible).

% evento(Luminaria, Evento, Hora): aquí, los cierres «reparada(Cuadrilla)».
:- dynamic evento/3.
evento(l30, reparada(cuadrilla1), 100).
evento(l33, reparada(cuadrilla1), 101).
evento(l32, reparada(cuadrilla1), 100).
evento(l40, reparada(cuadrilla1),  98).
evento(l41, reparada(cuadrilla1), 102).
evento(l42, reparada(cuadrilla1),  30).
evento(l31, reparada(cuadrilla2), 100).
evento(l50, reparada(cuadrilla2), 100).
evento(l52, reparada(cuadrilla2), 100).
evento(l38, reparada(cuadrilla3),  60).
evento(l39, reparada(cuadrilla3),  62).
evento(l46, reparada(cuadrilla3), 190).
