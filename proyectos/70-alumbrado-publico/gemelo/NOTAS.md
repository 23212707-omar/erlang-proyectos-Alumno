# Notas del gemelo — #70 Alumbrado público

*González Cristóbal Omar (23212707) · TecNM Tijuana · Programación Lógica y Funcional*

Gemelo digital del proyecto #70 en SWI-Prolog. Cada situación del planteamiento tiene su zona de datos
(`zona_sN.pl`), sus pruebas (`pruebas_sN*.pl`) y se resuelve con las mismas reglas (`reglas.pl`). Los
datos y los números de decisión (rangos, ventanas, pesos, minutos) son hechos, no código: si cambia una
opinión, se cambia un hecho y el gemelo vuelve a decidir.

## Cómo correrlo

```bash
swipl zona_s1.pl reglas.pl        # situación 1 (igual con zona_s2 ... zona_s5; la 5 también tiene zona_s5b)
# las pruebas se corren con el mismo comando que has usado para los suites
```

| Situación | Zona | Pruebas (todas en verde) |
|-----------|------|--------------------------|
| 1. Quince reportes, ¿cuántos postes? | `zona_s1.pl` | `pruebas.pl` (12) |
| 2. Un circuito caído o fallas sueltas | `zona_s2.pl` | `pruebas_s2.pl` (16), `pruebas_s2c.pl` (9) |
| 3. «Ya la reparamos» | `zona_s3.pl` | `pruebas_s3.pl` (16), `s3b` (8), `s3c` (8) |
| 4. La clínica, la primaria y el tramo oscuro | `zona_s4.pl` | `pruebas_s4.pl` (10), `s4b` (15), `s4c` (9), `s4d` (13) |
| 5. El día que no alcanza para todo | `zona_s5.pl`, `zona_s5b.pl` | `pruebas_s5.pl` (18), `s5b` (12), `s5c` (9), `s5d` (11), `s5e` (3) |

Se escribió primero la prueba y luego la regla, una situación a la vez.

## Principios que se repiten en todo el gemelo

- *Los errores no cuestan igual:* fusionar de más deja una falla sin atender y nadie lo nota; separar de
  más solo cuesta una visita. Ante la duda, el gemelo se inclina por el error barato.
- *Revisar no es culpar:* sin evidencia no se acusa; se dice «conviene revisar» y se da la razón.
- *«No lo sé» es una respuesta válida:* si faltan datos (sin sensor, sin lecturas), el gemelo lo dice.
- *Dos datos para decidir en grande:* una sola lectura no manda a una cuadrilla al tablero.
- *Todo se explica:* cada decisión devuelve la regla o los indicios que la produjeron.

---

## Situación 1 — Quince reportes, ¿cuántos postes?

**Qué pasaba.** Muchas personas reportan el mismo poste escribiendo la dirección a su manera.
Fusionar de más deja una luminaria apagada sin atender; fusionar de menos manda a la cuadrilla
muchas veces al mismo lugar.

**Cómo lo resuelve el gemelo (reglas en español).**

1. De un reporte se sacan las palabras (minúsculas, sin puntuación).
2. El reporte menciona una calle si alguna palabra es el nombre de una calle con luminarias.
3. Si menciona un lugar conocido del mapa (`lugar/1`), las candidatas son las luminarias de esa
   calle junto a ese lugar (`referencia/2`). Si ninguna está junto a ese lugar, no hay candidata.
4. Si no menciona ningún lugar conocido, las candidatas son todas las luminarias de la calle.
5. La telemetría poda: de cada candidata se mira su última lectura de corriente. Con corriente
   (dentro de rango) se descarta; sin corriente o sin sensor se conserva.
6. Veredicto: una candidata → `asignado(L)`; varias → `ambiguo(lista)`; ninguna desde el inicio →
   `sin_candidata`; todas descartadas por tener corriente → `no_corroborado(lista)`.
7. Dos reportes son la misma falla si los dos están asignados a la misma luminaria y no hubo
   una reparación de esa luminaria entre sus horas. Con evidencia débil no se fusionan.
8. La explicación de un reporte lista los indicios usados: calle, lugar, candidatas iniciales y lo
   que dijo el sensor de cada una.

**Por qué así.**

- *No fusionar con evidencia débil:* si fusionas de más, una luminaria apagada queda sin atender y
  nadie lo nota; si separas de más, solo se hace una visita de más, que se ve y es barata.
- *Que la falla siga abierta, no la hora cercana:* si la cuadrilla tarda, dos reportes con muchas
  horas de diferencia pueden ser la misma falla. Lo que los separa es una reparación en medio.
- *`no_corroborado` en vez de `sin_candidata`:* si el sensor dice que sí hay corriente, el reporte
  sí apunta a una luminaria; es el sensor quien lo contradice.

**Supuestos (declarar en la entrega).**

- `referencia/2` y `lugar/1` no vienen del vocabulario base: los agregué para ubicar lugares.
- Las horas son horas desde el inicio del escenario; el «ahora» es un hecho (`ahora/1`).
- Se usa la última lectura de corriente sin importar qué tan vieja sea (pendiente definir cuánto
  silencio vuelve dudoso a un sensor).
- Una reparación separa dos reportes solo si ocurre estrictamente entre sus horas.
- Si un reporte menciona dos lugares, se unen las candidatas (no se intersectan).
- Las palabras se comparan sin acentos (de momento no se normalizan los acentos).

**Consultas para la demo.**

```prolog
?- veredicto(r4, V), explicacion(r4, E).      % asignado(l3): la poda quitó a l4
?- veredicto(r5, V).                          % ambiguo([l1,l3])
?- misma_falla(r1, r2).                       % true
?- assertz(user:evento(l1, reparada(cuadrilla1), 12)), misma_falla(r1, r2).   % false
```

---

## Situación 2 — Un circuito caído o fallas sueltas

**Qué pasaba.** Se apagan varias luminarias de un circuito a la vez. Cambiar lámparas de un circuito
sin energía no arregla nada: la causa es el tablero. Pero ningún dato dice «circuito caído».

**Cómo lo resuelve el gemelo (reglas en español).**

1. De un circuito se cuentan sus luminarias con sensor: cuántas están sin corriente y cuántas con
   corriente. Las que no tienen sensor no cuentan.
2. Estado del circuito: con corriente en 2 o más → `con_energia`; con corriente en 1 y alguna sin
   corriente → `sospechoso(contradiccion)`; sin corriente en 2 o más y ninguna con corriente → `caido`;
   sin corriente en 1 y ninguna con corriente → `sospechoso(un_solo_sensor)`; si no hay ninguna sin
   corriente → `sin_evidencia`.
3. Un tablero está sin energía si alimenta un circuito `caido`: esa causa común se deduce.
4. Una luminaria está apagada con certeza si su sensor dice sin corriente, o si no tiene sensor y su
   circuito está caído (si el tablero no tiene energía, no puede estar encendida). Es solo probable si
   su circuito es sospechoso. En otro caso no se sabe.
5. Un reporte asignado a una luminaria de un circuito caído es efecto del tablero (aunque la luminaria
   tenga su propio sensor sin corriente); de un circuito sospechoso, posible efecto; de otro circuito,
   falla propia. Si el reporte es ambiguo pero todas sus candidatas son del mismo circuito caído, sigue
   siendo efecto del tablero.
6. El camino de la causa a la luminaria es tablero → circuito → luminaria.

**Por qué así.**

- *Dos sensores para confirmar y dos para descartar:* un sensor puede dar un dato falso; pedir dos
  evita tomar una decisión grande (mandar la cuadrilla al tablero) con un solo dato.
- *Una luminaria sin sensor en un circuito caído está apagada con certeza:* es una consecuencia
  lógica, no una suposición; nadie la midió ni la reportó.
- *Un reporte ambiguo entre postes pero del mismo circuito caído sigue siendo efecto del tablero:*
  la ambigüedad que no se resuelve entre postes sí se resuelve a nivel de circuito.
- *No se revisa el foco mientras no se restablezca el tablero:* si después sigue apagada, entonces sí
  es falla propia (se retoma en la situación 5).

**Supuestos (declarar en la entrega).**

- Se piden 2 sensores para confirmar una caída y 2 con corriente para descartarla.
- «Sin corriente» es un valor fuera de `rango(corriente, 1, 10)`, no solo 0.
- «De golpe» (que se apagaran en el mismo momento) queda para una segunda vuelta.
- `posible_efecto` para circuitos sospechosos es decisión mía, no viene del planteamiento.
- Un circuito con un solo sensor no se puede confirmar ni descartar solo con sensores.

**Consultas para la demo.**

```prolog
?- forall(apagada(L, N), format("~w: ~w~n", [L, N])).   % 13 luminarias y su certeza
?- estado_circuito(C, E).                               % pulsar ; para ver los cinco
?- causa_reporte(rb, C).                                % efecto(t2) aunque sea ambiguo entre postes
?- camino(l7, P).                                       % [t2, c2, l7]
```

---

## Situación 3 — «Ya la reparamos»

**Qué pasaba.** Una cuadrilla cerró una falla como reparada y días después llega un reporte del
mismo lugar. El registro dice «reparada» pero el sensor puede decir que la corriente nunca volvió.
Hay que decidir, con evidencia, si fue un cierre malo o una falla nueva, y qué más conviene revisar.

**Cómo lo resuelve el gemelo (reglas en español).**

1. Un cierre es un evento `reparada(Cuadrilla)` de una luminaria en una hora.
2. Un cierre es dudoso si después del cierre hay lecturas del sensor y ninguna está dentro de
   `rango`. Con 2 o más lecturas es dudoso fuerte; con una sola, dudoso débil.
3. Un reporte es reincidencia de un cierre si está asignado a esa luminaria (reglas de la situación 1),
   llegó después del cierre y a menos de 168 horas (una semana).
4. Estado de un cierre: `confirmado` si hay una lectura posterior con corriente (gana sobre todo lo
   demás); `contradicho` si es dudoso fuerte o tuvo reincidencia; `sin_verificar` en cualquier
   otro caso.
5. Causa de una reincidencia (del cierre más reciente): `falla_nueva` si el cierre estaba confirmado;
   `cierre_dudoso` si es dudoso fuerte; `cierre_dudoso_debil` si es dudoso débil; `no_se_sabe` si
   no hay datos (por ejemplo, sin sensor).
6. Revisión de un cierre contradicho: primero se descarta que la culpa sea del circuito (si su circuito
   está `caido`, `explicado(circuito(C))`). Si no, se revisan los otros cierres de la misma cuadrilla
   hechos a 24 horas o menos y no confirmados: primero los contradichos y luego los sin verificar,
   cada grupo por hora.

**Por qué así.**

- *Separar el reloj del sensor:* que sea reincidencia solo depende de cuánto tiempo pasó, y eso siempre
  se sabe. Por qué falló otra vez depende del sensor, y a veces no hay. Así el gemelo dice lo que
  sabe y calla lo que no.
- *El sensor confirma:* si después del cierre hubo corriente, la reparación funcionó en algún momento;
  una falla posterior es nueva aunque sea dentro de la semana.
- *Antes de culpar a la cuadrilla, mirar el circuito:* si el tablero está caído, un foco bien cambiado
  seguirá apagado. Esto reutiliza la situación 2.
- *Revisar no es culpar:* una visita extra es barata y acusar a una cuadrilla sin evidencia no.
  El gemelo dice «conviene revisar» y da la razón.
- *Los confirmados no se revisan:* además son evidencia a favor de la cuadrilla.

**Supuestos (declarar en la entrega).**

- Una semana = 168 horas y la ventana de revisión = 24 horas (son datos `ventana/2`, se cambian ahí).
- Se piden 2 lecturas posteriores para decir «dudoso fuerte»; una sola es evidencia débil, y la
  evidencia débil por sí sola no contradice un cierre.
- Un circuito solo sospechoso no exonera a la cuadrilla; solo el caído.
- Solo cuentan como reincidencia los reportes asignados a una luminaria; un reporte ambiguo no.
- Solo se usan los eventos `reparada`; `cerrada` no se usa en esta situación.
- La ventana de 24 horas cuenta hacia atrás y hacia adelante del cierre dudoso.

**Consultas para la demo.**

```prolog
?- forall(cierre(L,_,H), (estado_cierre(L,H,E), format("~w ~w: ~w~n",[L,H,E]))).
?- causa_reincidencia(rp1, C).      % cierre_dudoso: misma falla
?- causa_reincidencia(rp2, C).      % falla_nueva
?- revision(l30, 100, R).           % qué otros cierres de la cuadrilla1 revisar
?- revision(l50, 100, R).           % explicado(circuito(c8)): es el tablero
?- cierre(L, cuadrilla1, H).        % pulsar ;  para ver el backtracking, un cierre por vez
```

---

## Situación 4 — La clínica, la primaria y el tramo oscuro

**Qué pasaba.** El día alcanza para una sola reparación en el sector. Una falla está frente a una
clínica; en otra calle hay tres apagadas seguidas junto a una primaria y un cruce peligroso, y su
falla más antigua está por vencer la meta de 72 h. Las dos partes tienen razón; a una se le va a fallar.

**Cómo lo resuelve el gemelo (reglas en español).**

1. La hora de una falla es la de la primera lectura sin corriente de su racha actual (las lecturas fuera
   de rango posteriores a la última que tuvo corriente).
2. Las luminarias apagadas con certeza que son contiguas forman un grupo. Cada grupo es un lugar al
   que ir, una visita.
3. Un grupo de 3 o más luminarias es un tramo oscuro. Nadie lo mide: se deduce de la contigüidad.
4. El peso de un lugar es la suma del peso de los sitios sensibles de sus luminarias (primaria 3,
   cruce peligroso 2, clínica 1), más 1 si es un tramo oscuro.
5. La antigüedad de un lugar son las horas desde su falla más antigua. Está vencido si pasó de 72 h.
6. Orden de atención: primero los vencidos; luego el de mayor peso; luego el más antiguo.
7. La decisión es el primero del orden, con la regla que lo separó del segundo: `ya_vencida`,
   `mayor_peso` o `mas_antigua`.
8. A quien se le falla: cada lugar pospuesto, con lo que pasa si espera un día (`cumple_meta(holgura)` o
   `incumple_meta(exceso)`) y qué tendría que cambiar para atenderlo también: una visita más, o más
   peso, o más antigüedad, según la regla que lo hizo perder.

**Por qué así.**

- *Una sola regla de desempate, escrita una vez:* justifica cada orden, también el que a nadie le gusta.
- *Primaria 3, cruce 2, clínica 1:* a la primaria los niños pueden ir solos o en grupo; el cruce se pasa
  por obligación, a veces sin compañía; a la clínica de consulta se va de día, casi siempre
  acompañado y casi siempre adultos.
- *Los pesos son datos (`peso/2`), no código:* si cambia la opinión (por ejemplo, un hospital con
  urgencias), se cambia un número y el gemelo vuelve a decidir.
- *La vencida antes que el peso:* la meta de atención es un compromiso; una falla que ya lo rompió no
  puede esperar a que otra más importante se atienda.
- *Decir a quién se le falla y cuánto le queda:* a las 100 h el gemelo atiende el tramo porque es la
  única falla que incumpliría su meta si espera (18 h de más); a la clínica se le falla, pero su meta
  se cumple atendida mañana (38 h de holgura).
- *Qué tendría que cambiar:* con peso 1, la clínica nunca le gana a un tramo con primaria; haría
  falta una visita más ese día, o que pesara más de 6 (por ejemplo, si fuera un hospital con urgencias).

**Supuestos (declarar en la entrega).**

- Pesos 3, 2 y 1; los sitios de un mismo lugar suman; un tramo oscuro suma 1 y empieza en 3 contiguas.
- La clínica es de consulta y de día, sin urgencias.
- Una reparación es una visita a un lugar: el tramo de tres cuenta como una sola visita.
- Solo las apagadas con certeza forman grupos; las «probablemente apagadas» no.
- La hora de la falla sale de las lecturas; una luminaria apagada solo por deducción de circuito, sin
  sensor, no tiene hora y quedaría fuera de la antigüedad.
- Esperar un día son 24 h; llegar justo a 72 h todavía cumple la meta.
- El caso de empate total (mismo peso, misma antigüedad, mismo estado) no se probó con este escenario.
- El «ahora» es un hecho que las pruebas cambian para probar otras horas (100, 107, 133).

**Consultas para la demo.**

```prolog
?- decision(D, R).                                  % atender([l95,l96,l97]), mayor_peso
?- orden_atencion(O).                               % el orden completo
?- pospuesto(G, S, C).                              % pulsar ; para ver a cada pospuesto
?- peso_grupo([l95,l96,l97], P).                    % 6: primaria 3 + cruce 2 + tramo 1
?- retractall(ahora(_)), assertz(ahora(133)), orden_atencion(O).   % Fresnos pasa antes que la clínica
```

(La última cambia el «ahora»: cierra y abre `swipl` para volver a las 100 h.)

---

## Situación 5 — El día que no alcanza para todo

**Qué pasaba.** Hay más fallas que horas en el día. Dos cuadrillas, una jornada de 8 horas, un
tablero caído que deja apagado todo un circuito y no se puede reparar ninguna luminaria de ese circuito
hasta restablecerlo, luminarias altas que cuestan más tiempo, traslados entre calles, y en algún momento
una de las cuadrillas se queda sin camión. La pregunta ya no es «¿qué atiendo primero?» (eso fue la
situación 4), sino «¿qué cabe hoy, quién va adónde, en qué orden, y qué se queda fuera?».

**Cómo lo resuelve el gemelo (reglas en español).**

1. Una visita es un lugar al que ir (un grupo de luminarias contiguas, como en la situación 4).
   Su costo es la suma de los minutos de sus luminarias: 25 min por luminaria, 40 si es más alta que el
   límite (6 m).
2. Ir de un lugar a otro cuesta distancia ÷ 50 m por minuto. La cuadrilla empieza en el depósito, o donde
   esté (`ubicacion_cuadrilla/2`), y no regresa al depósito.
3. Restablecer el tablero es una tarea más (60 min), con lugar propio. Es requisito de toda visita cuyas
   luminarias cuelguen de un circuito caído, salvo que el tablero ya esté restablecido (hecho).
4. Una cuadrilla tiene de capacidad lo que le queda de jornada (480 min desde el inicio de la jornada, menos
   lo que ya pasó hasta `ahora`). Sin camión no se traslada y su capacidad es 0.
5. La misma cuadrilla que restablece el tablero repara las luminarias de su circuito (supuesto: así no
   hay que sincronizar a dos cuadrillas).
6. Un plan reparte las tareas obligatorias entre las cuadrillas, en un orden, de modo que cada ruta
   quepa en su capacidad y se respeten las dependencias. El gemelo enumera todos los planes válidos.
7. Las visitas obligatorias son las que ordena la situación 4 (vencidas, peso). Las demás son opcionales
   y se hacen solo si sobra tiempo.
8. Si hay al menos un plan, el resultado es `plan(Rutas)`. Si no, `sin_plan(Parcial, NoCaben, Falta)`:
   el mejor plan parcial (las primeras del orden de la situación 4 que sí caben), lo que no cabe, y qué
   recurso haría falta: `minutos(N)` (minutos extra de jornada, con el mejor reparto y orden) o
   `camion(C)` (la cuadrilla sin camión que, con camión, resolvería el día).

**Por qué así.**

- *Reutilizar el orden de la situación 4 para sacrificar:* cuando algo no cabe, se queda fuera lo que la
  situación 4 ya había juzgado menos urgente. No se inventa una segunda opinión sobre prioridades.
- *El tablero como una tarea:* no es una excepción en el código; es una visita con costo y lugar. Por eso
  sus 60 min y su traslado entran en la cuenta sin una regla especial.
- *`minutos(N)` es el mínimo de los máximos excesos:* se prueban todos los repartos y órdenes; para cada
  uno se mide cuánto se pasa la peor cuadrilla; se queda el mejor. A las 206 son 60 min, no más.
- *`camion(C)` es una hipótesis, no un cambio:* el gemelo pregunta «¿y si C tuviera camión?» con los
  mismos hechos y llama a `plan_para/3`; no modifica `cuadrilla/2`. Se comprobó que cuadrilla2 sigue
  `sin_camion` después de consultar.
- *Decir qué falta, no solo que falla:* un «no hay plan» no sirve a quien asigna. «Con 60 minutos o con el
  camión de la cuadrilla2 sí alcanza» sí.
- *Sin cortes:* las decisiones son `if-then-else` y `findall`; así las consultas explican el camino.

**Lo que se ve a lo largo del día (misma zona, otra hora).**

| Hora | Qué cambió | Resultado |
|------|------------|-----------|
| 200 (inicio) | Todo apagado, dos cuadrillas con camión | 40 planes válidos |
| 205 | Se repararon A y B, tablero restablecido, cuadrilla2 sin camión | un solo plan: cuadrilla1 hace Olmos y luego Fresnos (180 de 180 min restantes) |
| 206 | Pasó una hora: a cuadrilla1 le quedan 120 min | `sin_plan`: Fresnos cabe; Olmos no; falta `minutos(60)` o `camion(cuadrilla2)` |
| 207 | Pasó otra hora: le quedan 60 min | `sin_plan`: no cabe ninguna; falta `minutos(120)` (el camión de cuadrilla2 ya no basta) |

**Supuestos (declarar en la entrega).**

- 480 min de jornada; 25 min por luminaria (40 si pasa de 6 m); 1 min cada 50 m; tablero 60 min.
- La cuadrilla que restablece el tablero repara las luminarias de ese circuito.
- Sin camión: no se traslada y su capacidad es 0; no se le asigna nada.
- No hay regreso al depósito; las cuadrillas empiezan en el depósito o en `ubicacion_cuadrilla/2`.
- Una visita no se parte entre cuadrillas ni entre días.
- Los 40 planes del inicio incluyen planes poco prácticos (por ejemplo, una cuadrilla sin nada); el gemelo
  dice cuáles son válidos, no cuál es el más bonito. Rankear planes queda como mejora.
- La capacidad baja con el reloj: cada hora que pasa se pierden 60 min de jornada.
- El «ahora» es un hecho que las pruebas y la demo cambian (200, 205, 206, 207).

**Consultas para la demo.**

```prolog
% swipl zona_s5.pl reglas.pl
?- planes(Ps), length(Ps, N).                       % N = 40: lo que se puede hacer hoy
?- tareas_del_dia(T).                               % las visitas y el tablero

% swipl zona_s5b.pl reglas.pl
?- resultado_dia(R).                                % plan o sin_plan, con lo que falta
?- retractall(ahora(_)), assertz(ahora(206)), resultado_dia(R).
?- retractall(ahora(_)), assertz(ahora(207)), resultado_dia(R).
?- cuadrilla(cuadrilla2, E).                        % sigue sin_camion: la hipótesis no cambió hechos
```

---

## Qué resolví en Erlang y qué en Prolog

*(Pendiente: se escribe al cerrar la demo.)*

## Reflexión

*(Pendiente: media página.)*
