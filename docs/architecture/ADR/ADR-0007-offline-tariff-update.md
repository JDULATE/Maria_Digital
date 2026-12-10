# ADR-0007 — Actualización offline de tarifas

**Estado:** Aceptado (Fase 0A)
**Fecha:** 9 de diciembre de 2026

## Contexto

El núcleo funciona sin Internet. Una actualización de tarifas (y de mapas) debe ser iniciada por el usuario, fuera de un viaje activo, y nunca bloquear un viaje.

## Decisión

- Sin red necesaria para: abrir, crear viaje, leer GPS, calcular distancia, calcular importe con paquete instalado, dibujar trazo, guardar/recuperar viajes, finalizar, generar recibos, ver historial, comparar manualmente.
- Actualización de tarifas: iniciada por el usuario, fuera de viaje activo; nunca bloquea un viaje.
- Si el teléfono está sin red indefinidamente, el núcleo sigue con el paquete instalado.
- UI muestra siempre: versión y vigencia del paquete (vigente/vencido/demo), calidad GPS y estado de medición.
- Sin llamadas HTTP ocultas; auditoría de red en CI.
- Importación con verificación de checksum/firma; rechazar paquetes corruptos o versión no soportada sin bloquear la app.
- Paquetes no forman parte del binario base cuando sean grandes (mapas).

## Consecuencias

- El motor tarifario nunca depende de red.
- Paquetes tarifarios se distribuyen como archivos importables (JSON/CBOR firmados).

## Supuestos

- El mecanismo de distribución verificada (firma/checksum) se define en Fase 3; no inventar protocolo.
- Sin backend propio; cualquier descarga futura es iniciada por el usuario y opcional.
