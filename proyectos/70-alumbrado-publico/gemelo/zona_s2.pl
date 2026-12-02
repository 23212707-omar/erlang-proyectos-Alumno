% Escenario de la situación 2: circuitos caídos o fallas sueltas.
% Calles, colonia y folios son inventados. Las horas son horas desde el inicio del escenario.
% Se prueba por separado de zona_s1.pl (no se cargan juntos).

ahora(20).

% rango(Variable, Minimo, Maximo): lo normal. Fuera del rango es «sin corriente».
rango(corriente, 1, 10).

% circuito(Circuito, Tablero)
circuito(c2, t2).
circuito(c3, t3).
circuito(c4, t4).
circuito(c5, t5).
circuito(c6, t6).

% luminaria(Luminaria, Calle, Circuito)
% c2: el ejemplo A (tres sensores sin corriente). Cruza dos calles.
luminaria(l5,  pinos,   c2).
luminaria(l6,  pinos,   c2).
luminaria(l7,  pinos,   c2).
luminaria(l8,  cedros,  c2).
luminaria(l9,  cedros,  c2).
luminaria(l10, cedros,  c2).
% c3: dos sensores con corriente y uno sin corriente.
luminaria(l24, cedros,  c3).   % misma calle que c2, otro circuito: reporte ambiguo entre circuitos
luminaria(l11, olmos,   c3).
luminaria(l12, olmos,   c3).
luminaria(l13, olmos,   c3).
luminaria(l14, olmos,   c3).
% c4: un solo sensor, sin corriente.
luminaria(l15, fresnos, c4).
luminaria(l16, fresnos, c4).
luminaria(l17, fresnos, c4).
% c5: dos sensores sin corriente y uno con corriente (contradicción).
luminaria(l18, sauces,  c5).
luminaria(l19, sauces,  c5).
luminaria(l20, sauces,  c5).
luminaria(l21, sauces,  c5).
% c6: un sensor con corriente y nada más.
luminaria(l22, robles,  c6).
luminaria(l23, robles,  c6).

% lectura(Luminaria, Variable, Valor, Hora). Las que no aparecen no tienen sensor.
lectura(l5,  corriente, 0, 19).   % c2: sin corriente
lectura(l8,  corriente, 0, 19).   % c2: sin corriente
lectura(l10, corriente, 0, 19).   % c2: sin corriente
lectura(l11, corriente, 5, 19).   % c3: con corriente
lectura(l12, corriente, 6, 19).   % c3: con corriente
lectura(l13, corriente, 0, 19).   % c3: sin corriente (falla propia)
lectura(l15, corriente, 0, 19).   % c4: sin corriente (único sensor)
lectura(l18, corriente, 0, 19).   % c5: sin corriente
lectura(l19, corriente, 0, 19).   % c5: sin corriente
lectura(l20, corriente, 5, 19).   % c5: con corriente
lectura(l22, corriente, 5, 19).   % c6: con corriente

% --- Paso C: lugares, referencias y reportes -------------------------------------------
% lugar(Palabra): lugares conocidos del mapa. referencia(Luminaria, Palabra): lugar junto a la luminaria.
lugar(pollos).
lugar(mercado).
lugar(primaria).
lugar(farmacia).
referencia(l6,  pollos).
referencia(l8,  mercado).
referencia(l13, primaria).
referencia(l16, farmacia).

% reporte(Reporte, Direccion escrita por el ciudadano, Hora)
reporte(ra, "Pinos, junto a los pollos",       19).   % -> l6 (sin sensor, circuito caido)
reporte(rb, "Pinos",                           19).   % -> ambiguo entre l5, l6, l7 (todas de c2)
reporte(rc, "Cedros, junto al mercado",        19).   % -> l8 (con sensor sin corriente, c2 caido)
reporte(rd, "Olmos, junto a la primaria",      19).   % -> l13 (sin corriente, c3 con energia)
reporte(re, "Fresnos, junto a la farmacia",    19).   % -> l16 (c4 sospechoso)
reporte(rf, "Cedros",                          19).   % -> ambiguo entre c2 y c3

% evento(Luminaria, Evento, Hora): sin reparaciones en esta situación.
:- dynamic evento/3.
