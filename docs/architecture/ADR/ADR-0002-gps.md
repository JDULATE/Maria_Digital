# ADR-0002 — Motor GPS y muestreo

**Estado:** Aceptado (Fase 0A) — perfil exacto pendiente de spike 0B
**Fecha:** 9 de diciembre de 2026

## Contexto

El GPS de un teléfono no es instrumento metrológico certificado. Hay que medir distancia con evidencia, detectar anomalías y minimizar batería/CPU.

## Decisión

- Un único motor de distancia en Dart puro, determinista, inyectable (interfaces `LocationProvider`, `Clock`).
- Muestreo adaptativo: ~1 muestra/s en movimiento sostenido (a calibrar con spike); menor frecuencia detenido con histéresis.
- Servicios nativos de ubicación (no sondeo repetido); sin geocodificación continua ni map-matching por punto.
- Sin solicitudes de ubicación fuera de un viaje activo.
- Android: servicio en primer plano con declaración de ubicación correspondiente + notificación persistente.
- iOS: modo de ubicación en segundo plano y flujo de permisos solo para viaje explícitamente activo.
- Liberar la ubicación inmediatamente al finalizar.
- Algoritmo: validación de rangos/tiempos → rechazo de duplicados/fuera de orden → umbral de precisión → distancia geodésica (Haversine o método mejor documentado) → velocidad/aceleración implícitas → rechazo de saltos imposibles → supresión de jitter con histéresis → acumulación de segmentos aceptados → vacíos largos marcados "no medidos" (no interpolados).
- Jitter con vehículo detenido: umbral de movimiento con histéresis documentados.
- Vacíos largos → "no medidos", no interpolados como verdad.

## Consecuencias

- Presupuestos de batería/RAM/CPU/almacenamiento por viaje se fijan con mediciones reales (spike 0B + Fase 7), no se inventan.
- No se promete seguimiento tras cierre forzado por el usuario.
- Detección de ubicación simulada solo cuando el SO la expone; una anomalía es motivo de revisión, no prueba de fraude.

## Supuestos

- Frecuencia ~1 Hz y umbrales son valores iniciales experimentales a calibrar.
- Elegir entre Haversine y un método mejor documentado tras revisión (no inventar).
