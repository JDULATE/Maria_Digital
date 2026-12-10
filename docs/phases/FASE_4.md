# FASE 4 — Trazo del recorrido y mapa offline opcional

> Leer junto con `AGENTS.md`. Referencia completa: `docs/masterprompt.md`. Criterios de salida obligatorios antes de avanzar.

Tareas obligatorias: lienzo simple con posición actual y polyline de muestras aceptadas; separación estricta entre dibujo y cálculo; rendimiento con viajes largos.

Tareas opcionales (solo si la medición de costo lo justifica): evaluar compatibilidad MapLibre/paquetes; elegir proveedor y licencia de datos; metadatos, checksum y atribución de paquetes; importación fuera de viaje; sin solicitudes de teselas durante un viaje.

Pruebas: modo avión con y sin paquete de mapa; paquete corrupto o versión no soportada; polyline de viaje largo; memoria y rendimiento.

Criterios de salida: el trazo simple funciona sin red y con consumo bajo medido; el taxímetro funciona sin ningún mapa; si se activó el mapa, funciona sin red en la región instalada y muestra atribución.
