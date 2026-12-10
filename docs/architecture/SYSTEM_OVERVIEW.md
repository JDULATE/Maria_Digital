# Visión general del sistema — María Digital

**Versión:** 1.1 · **Fecha:** 9 de diciembre de 2026

## 1. Visión

Aplicación móvil (Flutter, Android e iOS) que ofrece un taxímetro basado en GPS, con cálculo tarifario local, trazo del recorrido, historial y registros verificables, funcionando **sin Internet** con el mínimo consumo de recursos. Uso invitado primero; perfil de conductor local y opcional. Sin backend, sin QR, sin Bluetooth, sin sincronización.

## 2. Arquitectura por capas

```
Presentación (UI Flutter)
   |
Casos de uso / Aplicación
   |
Dominio (Dart puro)
   ├── TripSession        ├── GpsSample
   ├── DistanceEngine     ├── FareEngine
   ├── ComparisonEngine   ├── TripIntegrityChain
   └── ReceiptGenerator
   |
Puertos / Interfaces
   ├── LocationProvider   ├── TripRepository
   ├── TariffRepository   └── Clock
   |
Infraestructura
   ├── Adaptadores de ubicación Android/iOS
   ├── SQLite
   ├── Keychain / Keystore
   └── Exportación de archivos
```

Regla: el dominio **no** importa UI de Flutter, plugins, SQLite ni tipos de mapas. Todo se prueba con muestras GPS deterministas y un reloj falso inyectados mediante interfaces.

## 3. Módulos (paquetes)

- `app/` — aplicación Flutter (UI, navegación, widgets).
- `packages/gps_engine` — LocationProvider, muestreo, filtros, distancia, jitter, anomalías.
- `packages/fare_engine` — paquetes tarifarios, FareEngine, aritmética exacta, redondeo.
- `packages/trip_domain` — TripSession, máquina de estados, GpsSample, ReceiptGenerator, ComparisonEngine.
- `packages/integrity` — serialización canónica, cadena SHA-256, verificación.
- `assets/tariffs/` — paquetes tarifarios instalados (JSON/CBOR firmados).

Los paquetes se crean cuando llegue su fase; no crear módulos vacíos.

## 4. Principios no negociables (resumen)

1. Offline-first real (sin backend, Supabase, Firebase, mapas remotos, telemetría).
2. Mínimo consumo (sin GPS fuera de viaje activo).
3. Una sola app, un solo producto.
4. Invitado primero.
5. Cada usuario mide en su teléfono (sin QR/BT/sync).
6. Una sola lógica de cálculo.
7. Nada editable (distancia, tiempo, ruta, tarifa, total).
8. No prometer invulnerabilidad.
9. Regulación primero (prototipo/informativo).
10. Trazabilidad (requisito → issue → implementación → pruebas → evidencia).
11. No inventar APIs/versiones/normas.
12. Sin complejidad sin valor.

## 5. Flujo de un viaje

1. Abrir app → invitado por defecto (perfil conductor opcional).
2. Elegir categoría tarifaria.
3. Iniciar viaje → toma instantánea del paquete tarifario; GPS inicia.
4. Muestreo adaptativo; filtros; acumulación de distancia; redibujado desacoplado.
5. Finalizar → congela resumen, genera recibo local, libera GPS.
6. Historial, exportación, comparación manual.

## 6. Estados del viaje

`inactivo`, `solicitando_permiso`, `listo`, `activo`, `gps_degradado`, `gps_no_disponible`, `finalizando`, `completado`, `recuperado_tras_cierre`, `alerta_integridad`.

## 7. Almacenamiento local

- SQLite para viajes, muestras, eventos, historial.
- Escrituras agrupadas (transacciones) sin arriesgar pérdida de datos.
- Cadena hash SHA-256 por viaje (serialización canónica documentada).
- Claves en Keystore/Keychain solo donde haga falta.
- Cifrado de BD solo si la revisión de seguridad lo justifica.

## 8. Trazo del recorrido

- MVP: lienzo simple (CustomPainter) con polyline de muestras aceptadas + posición actual. Sin mapa base.
- Mapa offline: opcional posterior (Fase 4), solo si costo medido aceptable; paquetes regionales, nunca el país completo.

## 9. Comparación manual

- Dos personas miden el mismo viaje por separado.
- Pantalla de comparación: se ingresan distancia y monto del otro como datos "introducidos manualmente".
- Cálculo: diferencia porcentual y absoluta; piso Dmin = 1000 m; viajes cortos por diferencia absoluta; NO_CONCLUYENTE si calidad GPS insuficiente.
- Nunca modifica viajes propios.

## 10. Decisiones de arquitectura

Ver `docs/architecture/ADR/`.

## 11. Restricciones de plataforma

- Android: servicio en primer plano con declaración de ubicación correspondiente y notificación persistente durante el viaje.
- iOS: modo de ubicación en segundo plano y flujo de permisos solo para viaje explícitamente activo; verificar políticas de App Store.
- No prometer seguimiento tras cierre forzado por el usuario.

## 12. Auditoría de red

- Sin llamadas HTTP en el núcleo.
- CI incluye auditoría de dependencias de red; revisión de código busca URLs, SDKs remotos y analytics.
