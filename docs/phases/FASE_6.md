# FASE 6 — Integridad, señales antimanipulación y comparación

> Leer junto con `AGENTS.md`. Referencia completa: `docs/masterprompt.md`. Criterios de salida obligatorios antes de avanzar.

Tareas: serialización canónica de eventos; cadena SHA-256 por viaje; verificación al cargar y exportar; códigos de calidad y anomalía; señales de ubicación simulada de la plataforma; cálculo de comparación con **diferencia porcentual y absoluta, piso `Dmin` y estado NO_CONCLUYENTE**; textos que aclaran que una discrepancia no es prueba de fraude; documentación de las limitaciones de root/jailbreak y modelo de amenazas.

Pruebas: cadena válida y alterada; detección de muestras reordenadas o eliminadas; indicadores de ubicación simulada; saltos GPS; buena y mala precisión; límites de umbrales; viajes de distancia cero y muy cortos; la UI nunca acusa de fraude.

Criterios de salida: cualquier evento cambiado, borrado o reordenado se detecta; las alertas describen, no acusan; umbrales configurables y marcados como provisionales; ninguna afirmación de que falsificar el GPS sea imposible.
