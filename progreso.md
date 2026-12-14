# Progreso — María Digital

**Última actualización:** 14 de diciembre de 2026
**Repositorio:** https://github.com/JDULATE/Maria_Digital
**Commit actual:** `cae2565` (rama `feature/fase-3-motor-tarifario`, local, sin push)
**Ramas de trabajo:** `feature/fase-0a-cierre-legal` (`e175e61`), `feature/fase-1-base-flutter` (`48ffd49`), `feature/fase-2-gps-persistencia` (`cada6c2`)

---

## Fase 0A — Auditoría del repositorio, descubrimiento legal y metodológico

**Estado:** Completada (documentación) — investigación legal verificada.

### Qué se hizo
- Inspección del repositorio y sincronización de la documentación v1.1.
- `docs/legal/SOURCES.md`: registro de fuentes oficiales actualizado y verificado.
  - Ley 9078 (art. 2 def. 116, art. 35 inc. g) verificada en SINALEVI/PGR.
  - Ley 8968 (consentimiento informado, autodeterminación, retención 10 años) verificada en SINALEVI/PGR y PRODHAB.
  - Metodologías ARESEP S-12 (RE-0207-JD-2021) y S-13 (RE-0031-JD-2024) enlaces verificados en ARESEP.
  - Redondeo S-14 (Boletín 25-2026, 26/06/2026) verificado: múltiplo de ₡10 desde 01/07/2026.
  - Valores RE-0139-IT-2026 verificados en ARESEP oficial (09/12/2026).
  - Reglas de ubicación segundo plano Android/iOS documentadas (developer.android.com).
  - Fórmula tarifaria documentada: banderazo = primer km; variable = km adicional; demora = velocidad < frontera; redondeo = múltiplo de ₡10.
- `docs/legal/COSTA_RICA_REGULATORY_MATRIX.md`: S-03, S-04, S-11, S-12, S-13, S-14 marcadas como verificadas. S-10 (norma técnica CTP) permanece PENDIENTE como puerta regulatoria (plazo hasta 12/12/2026).
- `docs/architecture/SYSTEM_OVERVIEW.md`, ADR-0001..0008, `DEPENDENCY_SELECTION.md`, matriz de dispositivos, estrategia de pruebas.
- Commit `e175e61` en rama `feature/fase-0a-cierre-legal`.

### Qué falta
- Verificar publicación de la norma técnica del CTP (S-10) y respuesta a la consulta del propietario (plazo 12/12/2026).

---

## Fase 0B — Spike técnico GPS en dispositivos reales

**Estado:** Código listo; recolección de datos pendiente (requiere dispositivos reales).

### Qué se hizo
- App mínima en `spikes/gps_spike/` (Flutter) que registra muestras GPS, sin red, exporta CSV.
- `docs/spikes/GPS_SPIKE_REPORT.md`: plantilla del informe.
- Verificación local: `flutter pub get`, `dart format`, `flutter analyze` en verde (0 issues).

### Qué falta
- Ejecutar el spike en Android e iPhone reales y registrar mediciones (batería/h, RAM, CPU, error vs. referencia).
- Fijar presupuestos de recursos (RNF-015) a partir de datos medidos.
- Confirmar viabilidad de segundo plano en iOS o documentar alternativa.

---

## Fase 1 — Base Flutter y experiencia de una sola pantalla

**Estado:** Completada.

### Qué se hizo
- `app/`: aplicación Flutter con `pubspec.yaml`, `analysis_options.yaml`.
- `app/lib/main.dart`: pantalla principal con estados de viaje (inactivo/activo/completado/etc.), importe en grande (punto fijo, enteros), distancia, tiempo, lienzo del recorrido vacío, botón Iniciar/Finalizar, navegación a perfil local opcional y comparación manual, etiqueta PROTOTIPO/INFORMATIVO.
- `app/test/main_test.dart`: 4 widget tests (invitado inicia sin cuenta, transición de estados, navegación a perfil, navegación a comparación).
- `app/assets/tariffs/.gitkeep`: directorio para paquetes tarifarios.
- Commit `48ffd49` en rama `feature/fase-1-base-flutter`.

### Verificación
- `flutter pub get`, `dart format`, `flutter analyze` (sin errores/warnings), `flutter test` (4/4 pasadas).

---

## Fase 2 — Motor GPS y persistencia local del viaje

**Estado:** Completada.

### Qué se hizo
- `packages/gps_engine`: `GpsSample` (modelo de muestra), `DistanceEngine` (Haversine, filtros de validez, supresión jitter vehículo detenido, detección saltos imposibles), `LocationProvider` (puerto/interfaz). Dart puro, sin UI, sin plugins, sin red.
- `packages/integrity`: serialización canónica documentada, cadena SHA-256 por viaje, verificación de integridad, detección de manipulación (hash alterado, contenido modificado, encadenamiento roto).
- `packages/trip_domain`: `TripState` (máquina de estados con 10 estados), `TripSession` (ciclo de vida del viaje, inicio/activación/finalización/recuperación), `TripSummary` (resumen inmutable), `Clock` (port para pruebas deterministas con `SystemClock`/`FakeClock`).
- Pruebas unitarias: gps_engine (11), integrity (9), trip_domain (10) = 30 pruebas, todas pasadas.
- `flutter analyze`: sin errores ni warnings en los 3 paquetes.
- Commit `cada6c2` en rama `feature/fase-2-gps-persistencia`.

---

## Fase 3 — Motor tarifario determinista y paquetes de tarifas

**Estado:** Completada.

### Qué se hizo
- `packages/fare_engine`: `TariffPackage` (modelo con vigencia, categoría, autoridad, resolución, checksum), `RoundingPolicy` (redondeo múltiplo de ₡10 desde 01/07/2026), `FareEngine` (cálculo determinista con aritmética entera, nunca double), `FareCalculationBreakdown` (desglose para recibo/transparencia).
- `ReferenceTariffPackages`: 5 paquetes con valores RE-0139-IT-2026 verificados en ARESEP (sedán 870/870/3630, adaptado 780/780/3880, rural 960/960/3920, aeropuerto sedán 750/750/3810, aeropuerto microbús 750/750/4060) + paquete DEMO.
- Fórmula implementada: banderazo (primer km) + distancia adicional + demora (velocidad < frontera), redondeo según política del paquete.
- `app/lib/main.dart`: integración de fare_engine, importe calculado con motor tarifario, banderazo aplicado al iniciar viaje.
- Pruebas unitarias: fare_engine (19), todas pasadas. Widget tests app (4), todas pasadas.
- `flutter analyze`: sin errores ni warnings en todos los paquetes.
- Commit `cae2565` en rama `feature/fase-3-motor-tarifario`.

---

## Fase 4 — Trazo del recorrido (lienzo simple)
**Estado:** Completada (mapa offline opcional: no implementado, por decisión).
- `packages/trace_engine` (Douglas-Peucker, Viewport; 9 pruebas) y `app/lib/route_canvas.dart` (CustomPainter, tope de puntos dibujados, prueba con 5.000 puntos). Dibujo separado del cálculo.
- Pendiente: medir costo de CPU/batería en dispositivo real.

## Fase 5 — Perfil, historial, recibos, comparación manual
**Estado:** Casi completa. Persistencia SQLite (`app/lib/data/local_store.dart`: viajes inmutables, perfil, migraciones versionadas; 5 pruebas con sqflite_common_ffi), historial con exportación JSON y borrado explícito. Lógica en `packages/trip_export` (recibo determinista, JSON/CSV, filtros, perfil, comparación manual inmutable; 25 pruebas) y pantallas en `app/lib/screens.dart` (perfil, historial, recibo, comparación) con 8 pruebas de widget.
- Pendiente: PDF/archivo compartible (hoy la exportación copia JSON al portapapeles), prueba en dispositivo real de la base en disco.

## Fase 6 — Integridad y comparación
**Estado:** Parcial. `packages/comparison_engine` (umbrales provisionales, NO_CONCLUYENTE, códigos de anomalía, señal de ubicación simulada; 24 pruebas) + `docs/architecture/THREAT_MODEL.md`. Cadena SHA-256 en `packages/integrity`.
- Pendiente: conectar la cadena y la señal de ubicación simulada a la captura real de GPS.

## Fases 7–9
**Estado:** Solo documentación/borradores (requieren personas y dispositivos reales).
- Fase 7: `docs/testing/FIELD_VALIDATION_PROTOCOL.md`, `FIELD_REPORT_TEMPLATE.md` (todas las mediciones PENDIENTES).
- Fase 8: `docs/legal/REGULATORY_GAP_PLAN.md`, `CTP_ARESEP_CONSULTATION_DRAFT.md` (sin enviar; requiere revisión legal).
- Fase 9: `docs/release/*` (checklist, privacidad, retención, permisos, tarifas, notas). No existen `app/android` ni `app/ios`, ni LICENSE.

## GPS real integrado (14 dic 2026)
- `app/android` y `app/ios` generados; `geolocator` (ADR-0009); `GeolocatorProvider`, `TripRecorder` (conecta proveedor ↔ `DistanceEngine`), sellado de cadena SHA-256 al finalizar. Probado solo con proveedor falso (no hay Android SDK ni teléfono en este equipo).
- Corregidos 3 defectos de `gps_engine`: el vacío largo nunca se detectaba; el reposo (jitter y coordenadas idénticas) degradaba la calidad y contaba como rechazo; comparaba relojes distintos (time_inconsistency).
- Guía de prueba en teléfono: `docs/testing/ANDROID_DEVICE_TEST_GUIDE.md`.

## Medidor acumulativo y pruebas en Android (14 dic 2026)
- Probado en un Xiaomi 2409BRN2CL (Android 15): app instalada, 0 solicitudes de ubicación sin viaje, viaje real guardado con integridad válida.
- Encontrado y corregido: redondeo era a 10 centavos (no ₡10); fechas de vigencia erróneas; reposo contado como rechazo.
- Nuevo `FareMeter` (acumulado con piso en el mínimo; distancia o tiempo según velocidad frontera), confirmado por el propietario; equivalencia ARESEP pendiente de revisión legal (ADR-0004).

## Bloqueos que requieren al dueño
1. Instalar Android Studio/SDK y probar en el teléfono (guía arriba). Nunca se ha compilado un APK.
2. iPhone para iOS (segundo plano iOS sin declarar).
3. Verificar norma CTP (S-10), revisión legal, enviar consulta CTP/ARESEP.
4. Definir licencia, claves de firma, plazos de retención.
5. Autorizar push/merge a `main`.

---

## Software instalado en este entorno

- Flutter 3.50.2 (stable) + Dart 3.14.2 + DevTools (clonado en `C:/Users/ulate/flutter`).
- Verificado: `flutter analyze`, `dart format`, `flutter test` sobre app y todos los paquetes (verde).
- Pendiente: Android SDK (para `flutter build apk`) y Chrome (para web); el usuario gestionará Android/iOS.
- No se hizo push a GitHub (requiere autorización explícita).

---

## Próxima acción recomendada

1. Ejecutar el spike GPS en dispositivos reales y completar `docs/spikes/GPS_SPIKE_REPORT.md` (Fase 0B).
2. Verificar publicación de la norma técnica del CTP (S-10) antes del 12/12/2026 (puerta regulatoria Fase 0A).
3. Continuar con Fase 4 (trazo del recorrido sobre lienzo simple, CustomPainter).
4. Cuando se decida, hacer push de las ramas a `main` (requiere autorización explícita).