# FASE 2 — Motor GPS y persistencia local del viaje

> Leer junto con `AGENTS.md`. Referencia completa: `docs/masterprompt.md`. Criterios de salida obligatorios antes de avanzar.

Tareas: interfaz `LocationProvider` y adaptadores; flujo de permisos (primer plano y segundo plano durante un viaje activo); reloj monotónico; modelo de muestra y máquina de estados persistente; filtros de validación; motor de distancia geodésica; supresión de jitter con histéresis; detección de vacíos, saltos, mala precisión y velocidad imposible; persistencia transaccional; recuperación tras cierre inesperado; detener el GPS al finalizar; diagnósticos solo locales. Aplica el perfil de muestreo recomendado por el spike 0B y **fija los presupuestos de recursos medidos (RNF-015)**.

Pruebas: secuencias deterministas, jitter estacionario, saltos urbanos, tiempos desordenados, apagón GPS largo, baja precisión, cierre y reinicio forzados, modo avión, transiciones primer/segundo plano en Android e iOS.

Criterios de salida: pruebas del motor en verde; muestras inválidas nunca se suman en silencio; estado GPS visible; viaje completo sin red; sin recolección de ubicación fuera de un viaje activo.
