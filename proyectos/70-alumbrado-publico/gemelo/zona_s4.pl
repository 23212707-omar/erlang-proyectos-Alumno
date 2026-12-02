% Escenario de la situación 4: la clínica, la primaria y el tramo oscuro.
% Calles, colonia y folios son inventados. Las horas son horas desde el inicio del escenario.
% Se prueba por separado de zona_s1.pl, zona_s2.pl y zona_s3.pl (no se cargan juntos).

% El «ahora» es un hecho (dinámico para poder probar otras horas).
:- dynamic ahora/1.
ahora(100).

% rango(Variable, Minimo, Maximo): lo normal. Fuera del rango es «sin corriente».
rango(corriente, 1, 10).

% NUEVO (supuestos míos, como datos y no escondidos en las reglas):
meta_atencion(72).        % horas para atender una falla
horas_por_dia(24).        % «esperar un día»
tramo_oscuro_minimo(3).   % desde cuántas apagadas contiguas es un tramo oscuro
bono_tramo(1).            % lo que suma un tramo oscuro al peso del lugar

% peso(TipoDeSitio, Peso): cuánto pesa cada sitio sensible. Los sitios de un mismo lugar suman.
peso(primaria, 3).
peso(cruce_peligroso, 2).
peso(clinica, 1).

% circuito(Circuito, Tablero)
circuito(c20, t20).
circuito(c21, t21).
circuito(c22, t22).
circuito(c23, t23).

% luminaria(Luminaria, Calle, Circuito)
% Cedros: la clínica. l90 apagada, con sus vecinas encendidas.
luminaria(l89, cedros, c20).
luminaria(l90, cedros, c20).
luminaria(l91, cedros, c20).
% Olmos: tres seguidas apagadas (l95, l96, l97), junto a una primaria y a un cruce peligroso.
luminaria(l95, olmos, c21).
luminaria(l96, olmos, c21).
luminaria(l97, olmos, c21).
luminaria(l98, olmos, c21).
luminaria(l99, olmos, c21).
% Fresnos: dos seguidas apagadas, sin sitio sensible (no llegan a tramo oscuro).
luminaria(l100, fresnos, c22).
luminaria(l101, fresnos, c22).
luminaria(l102, fresnos, c22).
luminaria(l103, fresnos, c22).
% Pinos: una sola apagada, sin sitio sensible; una vecina encendida tiene un cruce.
luminaria(l110, pinos, c23).
luminaria(l111, pinos, c23).
luminaria(l112, pinos, c23).

% tramo(L1, L2): contiguas en la misma calle
tramo(l89, l90).
tramo(l90, l91).
tramo(l95, l96).
tramo(l96, l97).
tramo(l97, l98).
tramo(l98, l99).
tramo(l100, l101).
tramo(l101, l102).
tramo(l102, l103).
tramo(l110, l111).
tramo(l111, l112).

% sitio(Luminaria, Tipo): sitio sensible junto a la luminaria
sitio(l90, clinica).
sitio(l95, primaria).
sitio(l97, cruce_peligroso).
sitio(l112, cruce_peligroso).   % sitio de una luminaria ENCENDIDA: no debe sumar a nadie

% Telemetría: todas tienen sensor. La última lectura (hora 99) dice cuáles están apagadas.
% lectura(Luminaria, Variable, Valor, Hora)
lectura(l89,  corriente, 5, 99).
lectura(l90,  corriente, 0, 90).    % se apagó en la hora 90
lectura(l90,  corriente, 0, 99).
lectura(l91,  corriente, 5, 99).

lectura(l95,  corriente, 0, 34).    % la más antigua del tramo: se apagó en la hora 34
lectura(l95,  corriente, 0, 60).
lectura(l95,  corriente, 0, 99).
lectura(l96,  corriente, 5, 20).    % tenía corriente antes: la racha apagada empieza en la hora 40
lectura(l96,  corriente, 0, 40).
lectura(l96,  corriente, 0, 99).
lectura(l97,  corriente, 0, 50).
lectura(l97,  corriente, 0, 99).
lectura(l98,  corriente, 5, 99).
lectura(l99,  corriente, 5, 99).

lectura(l100, corriente, 0, 60).
lectura(l100, corriente, 0, 99).
lectura(l101, corriente, 0, 60).
lectura(l101, corriente, 0, 99).
lectura(l102, corriente, 5, 99).
lectura(l103, corriente, 5, 99).

lectura(l110, corriente, 0, 70).
lectura(l110, corriente, 0, 99).
lectura(l111, corriente, 5, 99).
lectura(l112, corriente, 5, 99).
