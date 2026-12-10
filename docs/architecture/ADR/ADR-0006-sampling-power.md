# ADR-0006 — Muestreo y presupuestos de recursos

**Estado:** Aceptado (Fase 0A) — valores a calibrar con spike 0B y Fase 7
**Fecha:** 9 de diciembre de 2026

## Contexto

Los presupuestos concretos (batería por hora, RAM pico, CPU, tamaño instalado, almacenamiento por viaje) se fijan con mediciones reales, no se inventan (regla 2).

## Decisión

- Ninguna solicitud de ubicación sin viaje activo.
- Perfil de muestreo inicial experimental:
  - Movimiento sostenido: ~1 muestra/s si las pruebas lo justifican.
  - Detenido: menor frecuencia, confianza en umbrales de movimiento con histéresis.
- Servicios nativos de ubicación, no sondeo repetido.
- Sin geocodificación continua; sin map-matching por punto.
- Escrituras a BD agrupadas sin arriesgar pérdida de datos.
- Redibujado de UI desacoplado de la recolección GPS.
- Liberar la ubicación inmediatamente al finalizar.
- Android: servicio en primer plano con declaración de ubicación correspondiente + notificación persistente.
- iOS: solo modo de ubicación en segundo plano y flujo de permisos necesarios para viaje explícitamente activo; verificar políticas de App Store.
- No prometer seguimiento tras cierre forzado por el usuario; documentar limitaciones por plataforma.

## Consecuencias

- Presupuestos (RNF-015) se fijan tras el spike 0B y se registran en `docs/testing/` con datos medidos.
- No ahorrar batería subcontando distancia.
- Cualquier tarea en segundo plano debe justificarse.

## Pendientes

- Spike 0B en dispositivos reales (Android e iPhone) con datos medidos.
- Matriz de dispositivos de referencia (ver `docs/testing/DEVICE_MATRIX.md`).
- Método de medición de rendimiento (ver `docs/testing/TEST_STRATEGY.md`).
