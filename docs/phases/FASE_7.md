# FASE 7 — Rendimiento, batería y validación en campo

> Leer junto con `AGENTS.md`. Referencia completa: `docs/masterprompt.md`. Criterios de salida obligatorios antes de avanzar.

Rutas repetibles: cielo abierto; calles urbanas densas; pasos bajo nivel y túneles; tráfico con paradas; esperas largas; curvas y zonas de montaña; caminos rurales; mala cobertura móvil; Android e iPhone montados de forma realista.

Protocolo: medir una ruta de referencia con un método calibrado; correr varios teléfonos a la vez con inicio y fin manuales; repetir rutas y registrar modelo, SO, clima, obstrucciones, precisión, distancia, batería y temperatura; comparar contra la referencia y entre teléfonos; registrar distancia faltante o sobrante y alertas; probar modo avión; pruebas de batería de una y varias horas; perfilar CPU, RAM y crecimiento del almacenamiento; ajustar el muestreo con evidencia; revisar los umbrales provisionales 3/5/10 % y el piso absoluto con las distribuciones medidas.

Presupuestos a medir: solicitudes de ubicación sin viaje = 0; solicitudes de red durante un viaje offline = 0; sin crecimiento no acotado de memoria; almacenamiento por viaje; CPU promedio y pico; batería por hora; tamaño instalado; tiempo de arranque; sin animación continua ni wakelocks innecesarios.

Criterios de salida: informe de campo versionado; envolvente de error documentada; consumo medido en Android e iOS; sin defectos críticos de caída o pérdida de datos; umbrales validados o explícitamente provisionales.
