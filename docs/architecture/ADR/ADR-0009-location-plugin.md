# ADR-0009 — Plugin de ubicación: geolocator

**Estado:** Aceptado provisionalmente (14 de diciembre de 2026) — se confirma o revierte con las mediciones del spike 0B / Fase 7 en un Android real.

## Contexto
`gps_engine` define el puerto `LocationProvider`. Hacía falta una implementación nativa para Android/iOS sin red, con ubicación simulada (`isMocked`), precisión y velocidad por muestra, y servicio en primer plano (ADR-0002). El spike 0B ya usa `geolocator`.

## Decisión
- Usar `geolocator` (^14) solo dentro de `app/lib/data/geolocator_provider.dart`; el dominio sigue siendo Dart puro.
- Android: `AndroidSettings` con servicio en primer plano y notificación persistente, sin wake lock; permisos `ACCESS_FINE/COARSE_LOCATION`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_LOCATION`, `POST_NOTIFICATIONS`. **Sin `INTERNET`** en el manifiesto principal (las compilaciones debug/profile de Flutter lo agregan solo para hot reload).
- No se pide permiso "siempre" (`requestBackgroundPermission` devuelve false).
- El stream de ubicación solo existe entre `start()` y `stop()` de un viaje; `dispose` lo cierra.
- iOS: solo `NSLocationWhenInUseUsageDescription`. El modo de ubicación en segundo plano de iOS queda **pendiente** de prueba en iPhone (no declarado).

## Consecuencias
- Presupuestos de batería/CPU: sin medir. Se fijan en Fase 7.
- Pendiente auditar licencia y tráfico de red del plugin (proceso de DEPENDENCY_SELECTION).
- La frecuencia de 1 s es un valor inicial a calibrar.
