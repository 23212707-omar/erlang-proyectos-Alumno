% Pruebas HTTP del endpoint /api/s4/decision.
% Se corren con:
%   swipl -g run_tests -t halt pruebas_api_s4.pl

:- use_module(library(plunit)).
:- use_module(library(http/http_open)).
:- use_module(library(http/json)).
:- use_module(library(utf8)).
:- use_module(library(aggregate)).
:- use_module(servidor).

:- begin_tests(api_s4).

con_servidor(Goal) :-
    setup_call_cleanup(servidor:iniciar('zona_s4.pl', 18084),
                       Goal,
                       servidor:detener).

pedir(Ruta, CodigoEsperado, Tipo, CORS, Dict) :-
    format(atom(URL), 'http://localhost:18084~w', [Ruta]),
    http_open(URL, Stream,
              [ status_code(Codigo),
                header(content_type, Tipo),
                header(access_control_allow_origin, CORS)
              ]),
    % JSON es UTF-8 (RFC 8259); application/json no lleva charset y http_open
    % abriría el flujo como octetos.
    set_stream(Stream, encoding(utf8)),
    setup_call_cleanup(true, json_read_dict(Stream, Dict), close(Stream)),
    Codigo == CodigoEsperado.

role_s4("atendida").
role_s4("pospuesta").

test(decision_a_las_100) :-
    con_servidor(
        ( pedir('/api/s4/decision', 200, Tipo, CORS, D),
          Tipo == 'application/json',
          CORS == '*',
          get_dict(zona, D, "zona_s4.pl"),
          get_dict(ahora, D, 100),

          get_dict(decision, D, Decision),
          get_dict(atender, Decision, Atender),
          get_dict(grupo, Atender, ["l95","l96","l97"]),
          get_dict(calle, Atender, "olmos"),
          get_dict(luminaria, Atender, "l95"),
          get_dict(regla, Atender, "mayor_peso"),

          get_dict(orden, Decision, Orden),
          length(Orden, 4),
          Orden = [O1|_],
          get_dict(posicion, O1, 1),
          get_dict(grupo, O1, ["l95","l96","l97"]),
          get_dict(calle, O1, "olmos"),
          get_dict(peso, O1, 6),
          get_dict(antiguedad, O1, 66),
          get_dict(margen, O1, 6),
          get_dict(vencida, O1, false),
          get_dict(tramo_oscuro, O1, true),

          get_dict(pospuestos, Decision, Pospuestos),
          length(Pospuestos, 3),
          Pospuestos = [P1|_],
          get_dict(grupo, P1, ["l90"]),
          get_dict(calle, P1, "cedros"),
          get_dict(si_espera, P1, _{tipo: "cumple_meta", horas: 38}),
          get_dict(que_cambiaria, P1, [C1,C2]),
          C1 = _{tipo: "capacidad_extra", valor: 1},
          C2 = _{tipo: "peso_mayor_que", valor: 6},

          get_dict(explicacion, D, Explicacion),
          get_dict(regla, Explicacion, "mayor_peso"),
          get_dict(comparacion, Explicacion, Comparacion),
          get_dict(ganador, Comparacion, Ganador),
          get_dict(grupo, Ganador, ["l95","l96","l97"]),
          get_dict(calle, Ganador, "olmos"),
          get_dict(peso, Ganador, 6),
          get_dict(segundo, Comparacion, Segundo),
          get_dict(grupo, Segundo, ["l90"]),
          get_dict(calle, Segundo, "cedros"),
          get_dict(indicios, Explicacion, Indicios),
          Indicios = [I1|_OtrosIndicios],
          get_dict(tipo, I1, "tramo_oscuro"),
          get_dict(grupo, I1, ["l95","l96","l97"]),
          get_dict(calle, I1, "olmos"),
          memberchk(_{tipo: "sitio", luminaria: "l90", sitio: "clinica", calle: "cedros"}, Indicios),
          get_dict(meta_horas, Explicacion, 72),

          get_dict(texto, D, Texto),
          get_dict(resumen, Texto, "Se atiende el grupo l95, l96 y l97 de la calle olmos: tiene mayor peso que las demás fallas."),
          get_dict(detalle, Texto, [Det1, _Det2, _Det3]),
          Det1 == "El grupo l90 de la calle cedros queda pospuesto: si espera un día cumple la meta con 38 horas de holgura; para atenderlo también haría falta una visita más, o que pese más de 6.",

          get_dict(resaltado, D, Resaltado),
          memberchk(_{luminaria: "l95", rol: "atendida"}, Resaltado),
          memberchk(_{luminaria: "l90", rol: "pospuesta"}, Resaltado),
          forall(member(R, Resaltado),
                 ( get_dict(rol, R, Rol), role_s4(Rol) )),

          get_dict(datos_grafica, D, Datos),
          get_dict(meta_horas, Datos, 72),
          get_dict(grupos, Datos, Grupos),
          length(Grupos, 4),
          Grupos = [G1|_],
          get_dict(grupo, G1, ["l95","l96","l97"]),
          get_dict(calle, G1, "olmos"),
          get_dict(peso, G1, 6)
        )).

test(decision_a_las_107) :-
    con_servidor(
        ( pedir('/api/s4/decision?ahora=107', 200, _, _, D),
          get_dict(ahora, D, 107),
          get_dict(decision, D, Decision),
          get_dict(atender, Decision, Atender),
          get_dict(regla, Atender, "ya_vencida"),

          get_dict(orden, Decision, [O1|_]),
          get_dict(antiguedad, O1, 73),
          get_dict(margen, O1, -1),
          get_dict(vencida, O1, true),

          get_dict(pospuestos, Decision, Pospuestos),
          Pospuestos = [P1|_],
          get_dict(grupo, P1, ["l90"]),
          get_dict(que_cambiaria, P1, Cambios),
          memberchk(_{tipo: "vencida_y_peso_mayor_que", valor: 6}, Cambios),

          get_dict(texto, D, Texto),
          get_dict(resumen, Texto, "Se atiende el grupo l95, l96 y l97 de la calle olmos: ya venció la meta de atención.")
        )).

% Los acentos viajan como UTF-8 real, no como texto mal decodificado.
test(acentos_en_utf8) :-
    con_servidor(
        ( format(atom(URL), 'http://localhost:18084~w', ['/api/s4/decision']),
          setup_call_cleanup(
              http_open(URL, Stream, []),
              ( set_stream(Stream, encoding(octet)),
                read_string(Stream, _Largo, Crudo)
              ),
              close(Stream)),
          string_codes("un día", EsperadoTexto),
          phrase(utf8_codes(EsperadoTexto), EsperadoBytes),
          string_codes(EsperadoCrudo, EsperadoBytes),
          aggregate_all(count,
                        sub_string(Crudo, _Antes, _Largo2, _Despues, EsperadoCrudo),
                        Veces),
          Veces > 0
        )).

test(ahora_invalido) :-
    con_servidor(
        ( pedir('/api/s4/decision?ahora=abc', 400, Tipo, CORS, D),
          Tipo == 'application/json',
          CORS == '*',
          get_dict(error, D, Error),
          Error \== ""
        )).

:- end_tests(api_s4).
