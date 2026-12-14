# Selección de dependencias — María Digital

**Versión:** 1.1 · **Fecha:** 9 de diciembre de 2026

Cada dependencia debe justificarse por costo en tamaño, memoria y batería (regla 2). Sin Supabase/Firebase/backend. Sin SDKs de analítica/publicidad.

## Categorías y candidatos

### Ubicación (GPS)

- Plugin mantenido de ubicación para Flutter (p. ej. `geolocator`) **o** canal de plataforma auditado propio.
- Criterio: soporte de muestreo configurable, permisos primer/segundo plano, indicador de ubicación simulada si el SO lo expone, sin dependencias de red.
- Decisión final: diferida al spike 0B y a la revisión de licencias. Ver issue "Técnico: selección y auditoría de plugin de ubicación".

### Persistencia local

- `sqflite` (SQLite) — estándar, auditado, transacciones. Preferido sobre ORMs pesados.
- Migraciones con pruebas.

### Hash / integridad

- `crypto` (SHA-256) — puro Dart, sin red.
- Serialización canónica propia (JSON/CBOR) documentada.

### Almacenamiento seguro

- `flutter_secure_storage` (Keystore/Keychain) — solo donde haga falta (claves), no datos masivos.

### Renderizado del trazo

- `CustomPainter` propio — sin motor de mapas. Sin dependencia adicional.

### Mapa offline (opcional, Fase 4+)

- Evaluar MapLibre Native + datos vectoriales (MBTiles/PMTiles). Solo si costo medido aceptable. Paquetes regionales, no país completo. Atribución OSM/ODbL.

### Exportación

- Generación de PDF/archivos locales con paquetes ligeros y verificados (decisión en Fase 5).

## Prohibidos

- Supabase, Firebase, backend, login remoto, analytics, telemetría, push, APIs de mapas/geocodificación remotos, Bluetooth, QR, sincronización.

## Proceso de adopción

1. Justificar en un ADR o issue.
2. Verificar licencia compatible.
3. Medir impacto en tamaño/RAM/batería.
4. Auditoría de red (sin HTTP oculto).
5. Aprobación antes de agregar a `pubspec.yaml`.

## Estado

Lista de candidatos preliminar; versiones no fijadas. Las versiones se resolverán con `flutter pub` y se registrarán en `pubspec.yaml` con restricciones acotadas.

## Adopciones registradas (Fase 5)

- `sqflite` + `path` + `path_provider`: persistencia SQLite local de viajes y perfil (ADR-0003). Sin red.
- `sqflite_common_ffi` (**solo dev_dependency**): permite probar el repositorio y las migraciones en la VM; no entra en el binario de la app. Pendiente: confirmar licencia en la auditoría de la Fase 9.
- `crypto` y `flutter_secure_storage` siguen declaradas en `app/pubspec.yaml` pero sin uso en `app/lib`; revisar y retirar si no se necesitan (regla 2).
- `geolocator` ^14 (Fase 5/ADR-0009): ubicación nativa. Pendiente auditoría de licencia y de red.
