---
name: "Gemelo Digital · Alumbrado Público"
description: "Sistema de diseño sobrio de centro de control sobre azul pizarra oscuro para despacho operativo de alumbrado público."
---

## Overview

Sistema de diseño para una herramienta de trabajo de despacho operativo de alumbrado público en una colonia de Tijuana. La interfaz prioriza la legibilidad inmediata, el alto contraste y la ausencia total de decoración innecesaria: fondo azul pizarra profundo, jerarquía tipográfica clara con texto nunca menor a 14 px, espacios amplios entre bloques y codificación de estados mediante color y forma simultáneamente.

El estilo es **Minimalismo técnico de centro de control**: superficies tonales oscuras bien diferenciadas, bordes sutiles de separación estructural, datos tabulares alineados y señales semánticas reservadas exclusivamente para el estado eléctrico y las decisiones del gemelo digital.

## Colors

La paleta parte de un azul pizarra profundo para reducir la fatiga visual en turnos de operación, con un azul técnico para controles activos y tokens semánticos dedicados para el estado de luminarias y decisiones de despacho. Ningún color de estado se usa de forma decorativa; siempre se acompaña de forma geométrica o etiqueta textual.

```yaml
colors:
  status-off: "#EF4444"
  on-status-off: "#1C1C1C"
  status-on: "#22C55E"
  on-status-on: "#052E16"
  status-warning: "#F59E0B"
  on-status-warning: "#1E1B18"
  status-unknown: "#94A3B8"
  on-status-unknown: "#0F172A"
  status-focus: "#38BDF8"
  on-status-focus: "#082F49"
  light:
    primary: "#0058BE"
    on-primary: "#FFFFFF"
    primary-container: "#2170E4"
    on-primary-container: "#FEFCFF"
    secondary: "#495E8A"
    on-secondary: "#FFFFFF"
    secondary-container: "#B6CCFF"
    on-secondary-container: "#405682"
    tertiary: "#924700"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#B75B00"
    on-tertiary-container: "#FFFBFF"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#F9F9FF"
    on-background: "#111C2D"
    surface: "#F9F9FF"
    surface-dim: "#CFDAF2"
    surface-bright: "#F9F9FF"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F0F3FF"
    surface-container: "#E7EEFF"
    surface-container-high: "#DEE8FF"
    surface-container-highest: "#D8E3FB"
    on-surface: "#111C2D"
    surface-variant: "#DEE2F2"
    on-surface-variant: "#424754"
    outline: "#727785"
    outline-variant: "#C2C6D6"
    inverse-surface: "#263143"
    inverse-on-surface: "#ECF1FF"
    inverse-primary: "#ADC6FF"
  dark:
    primary: "#ADC6FF"
    on-primary: "#002E6A"
    primary-container: "#4D8EFF"
    on-primary-container: "#001C46"
    secondary: "#B1C6F9"
    on-secondary: "#182F59"
    secondary-container: "#304671"
    on-secondary-container: "#9FB5E7"
    tertiary: "#FFB786"
    on-tertiary: "#502400"
    tertiary-container: "#DF7412"
    on-tertiary-container: "#351600"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#081425"
    on-background: "#D8E3FB"
    surface: "#081425"
    surface-dim: "#081425"
    surface-bright: "#2F3A4C"
    surface-container-lowest: "#040E1F"
    surface-container-low: "#111C2D"
    surface-container: "#152031"
    surface-container-high: "#1F2A3C"
    surface-container-highest: "#2A3548"
    on-surface: "#D8E3FB"
    surface-variant: "#424754"
    on-surface-variant: "#C2C6D6"
    outline: "#8C909F"
    outline-variant: "#424754"
    inverse-surface: "#D8E3FB"
    inverse-on-surface: "#263143"
    inverse-primary: "#005AC2"
```

## Typography

Se utiliza **Red Hat Display** para encabezados y frases de decisión por su claridad geométrica en pantallas de despacho, **Lato** para lectura de indicios, etiquetas y controles, y **Source Code Pro** para identificadores técnicos, horas y datos tabulares. Regla estricta del sistema: ningún nivel tipográfico es menor de `14px`.

```yaml
typography:
  display-md:
    fontFamily: "Red Hat Display"
    fontSize: 34px
    fontWeight: 700
    lineHeight: 42px
    letterSpacing: -0.25px
  display-md-mobile:
    fontFamily: "Red Hat Display"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Red Hat Display"
    fontSize: 26px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.15px
  headline-md:
    fontFamily: "Red Hat Display"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: 0px
  title-md:
    fontFamily: "Red Hat Display"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Lato"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Lato"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Lato"
    fontSize: 15px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Lato"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  mono-md:
    fontFamily: "Source Code Pro"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 20px
    letterSpacing: 0px
```

## Layout & Spacing

La interfaz de escritorio usa una retícula fluida de 12 columnas con proporción asimétrica 60 % / 40 % entre el área principal de inspección esquemática (izquierda) y la columna de decisión e indicios (derecha). Se emplea una escala estricta de 4 px con generoso espacio de respiro entre tarjetas (`24px`) y padding interno amplio (`24px`).

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  section: 40px
  page-margin: 24px
```

## Elevation & Depth

La jerarquía visual se construye mediante **capas tonales** (`surface` → `surface-container-low` → `surface-container` → `surface-container-high`) combinadas con bordes sutiles de 1 px (`outline-variant`). No se utilizan sombras difusas, desenfoques ni efectos de vidrio; el entorno debe sentirse sólido, plano y preciso como un tablero técnico.

## Shapes

Esquinas levemente redondeadas (`6px` a `8px`) para tarjetas y controles, con radios completos únicamente en puntos esquemáticos de luminarias y etiquetas de estado compactas.

```yaml
rounded:
  sm: 4px
  DEFAULT: 6px
  md: 8px
  lg: 12px
  full: 9999px
```

## Motion & Micro-interaction

Transiciones breves y mecánicas sin animaciones decorativas ni pulsaciones continuas. Los cambios de pestaña, hover en nodos del mapa y apertura de tarjetas de estado responden en `120ms` con desaceleración directa.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 180ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

- **Tono:** Directo, técnico, verificable y sin adjetivos innecesarios. La interfaz reporta exactamente lo que responde el gemelo digital sin calcular ni suavizar hechos.
- **Capitalización:** Tipo oración ("Mapa de fallas", "A quién se le falla", "No se pudo consultar el gemelo").
- **Números y unidades:** Formato tabular (`tabular-nums`), horas abreviadas como `h` con espacio (`54 h de 72 h`, `38 h de holgura`), e identificadores técnicos en fuente monoespaciada (`LUM-C04`, `TAB-N2`).
- **Estados visibles:** Carga explícita ("Consultando el gemelo…") y error directo con acción de reintento ("No se pudo consultar el gemelo").

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Tabs** → `@components/tabs.html` — `tabs-horizontal`, `tabs-with-icon`
