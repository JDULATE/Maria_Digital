# FASE 0B — Spike técnico GPS en dispositivos reales

> Leer junto con `AGENTS.md`. Referencia completa: `docs/masterprompt.md`. Criterios de salida obligatorios antes de avanzar.

**Objetivo:** descubrir pronto lo que puede romper el proyecto (exactitud, iOS en segundo plano, consumo). Es una app mínima y desechable, **no** la app definitiva.

Tareas:
1. App Flutter mínima que registre muestras GPS con hora monotónica, precisión y velocidad, sin red.
2. Probar en Android y en iPhone reales: pantalla bloqueada, app en segundo plano, modo avión.
3. Recorrer rutas de distancia conocida (cielo abierto y zona urbana) y comparar la distancia cruda contra la referencia.
4. Medir consumo de batería por hora, RAM y CPU con distintas frecuencias de muestreo.
5. Documentar permisos requeridos por plataforma y fallos observados (cortes en segundo plano, pérdida de señal).

Entregable: `docs/spikes/GPS_SPIKE_REPORT.md` con datos medidos, dispositivos usados, errores de distancia observados y recomendaciones de muestreo.

Criterios de salida: datos reales de exactitud y consumo en ambas plataformas; viabilidad del segundo plano en iOS confirmada o con alternativa documentada; el informe alimenta los presupuestos de recursos (RNF-015).
