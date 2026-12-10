# Progreso — María Digital

**Última actualización:** 9 de diciembre de 2026
**Repositorio:** https://github.com/JDULATE/Maria_Digital
**Commit actual:** `e5ef208` (rama `main`, local, sin push)

---

## Fase 0A — Auditoría del repositorio, descubrimiento legal y metodológico

**Estado:** Completada (documentación) — investigación legal en curso.

### Qué se hizo
- Inspección del repositorio (vacío en GitHub) y sincronización de la documentación v1.1.
- `docs/legal/SOURCES.md`: registro de fuentes oficiales (leyes, decretos, norma técnica CTP, tarifas y metodología ARESEP, BCCR).
- `docs/legal/COSTA_RICA_REGULATORY_MATRIX.md`: mapa de normas, artículos clave de la Ley 7969 (incl. reforma 2022 de arts. 58–59), puertas regulatorias, obligaciones Ley 8968, tarifas de referencia RE-0139-IT-2026, reglas de ingeniería y riesgos.
- `docs/architecture/SYSTEM_OVERVIEW.md`: arquitectura por capas, módulos, flujo de viaje, estados, almacenamiento, trazo, comparación.
- `docs/architecture/ADR/ADR-0001..0008`: Flutter, GPS/muestreo, almacenamiento/integridad, tarifas, trazo/mapa, muestreo/recursos, actualización offline, cifrado.
- `docs/architecture/DEPENDENCY_SELECTION.md`: candidatos y proceso de adopción.
- `docs/testing/DEVICE_MATRIX.md`, `docs/testing/TEST_STRATEGY.md`, `docs/testing/PERFORMANCE_MEASUREMENT.md`.
- 12 issues creados en GitHub (Fase 0A/0B, bloqueadores legales y técnicos, Fase 1 bloqueada).

### Por qué
- La Fase 0A exige validar la ley vigente, definir riesgos y dejar ADRs antes de construir. Sin matriz regulatoria y fuentes verificables no se puede implementar la fórmula tarifaria ni etiquetar el producto.
- Los ADRs fijan decisiones arquitectónicas (offline-first, Dart puro, SQLite, cadena SHA-256, lienzo simple) para que las fases posteriores no las reabran.

### Qué falta y por qué
- Lectura completa de la metodología ARESEP (S-12, S-13) y documentación de la fórmula exacta con citas. **Por qué:** la fórmula productiva no se implementa hasta confirmar banderazo/primer km, demora y redondeo en fuente oficial.
- Verificación de publicación de la norma técnica del CTP (plazo 12/12/2026) y respuesta a la consulta del propietario. **Por qué:** es la puerta regulatoria; mientras no exista, la app es prototipo/informativo.
- Revisión del texto consolidado de la Ley 9078 y de las obligaciones de la Ley 8968. **Por qué:** pendiente de lectura directa de fuentes oficiales.
- Confirmación de reglas de ubicación en segundo plano Android/iOS. **Por qué:** depende de documentación de plataforma actual.

---

## Fase 0B — Spike técnico GPS en dispositivos reales

**Estado:** Código listo; recolección de datos pendiente (requiere dispositivos reales).

### Qué se hizo
- App mínima en `spikes/gps_spike/` (Flutter) que registra muestras GPS con marca de tiempo, precisión, velocidad y rumbo, sin red, y exporta CSV.
- `docs/spikes/GPS_SPIKE_REPORT.md`: plantilla del informe con mediciones, dispositivos, errores y recomendaciones.
- Verificación local: `flutter pub get`, `dart format` y `flutter analyze` en verde (0 issues).

### Por qué
- El spike descubre pronto exactitud, consumo y viabilidad de segundo plano en iOS, que son los principales riesgos técnicos. Es desechable y no es la app definitiva.
- La recolección con hardware real complementa (no reemplaza) las pruebas unitarias.

### Qué falta y por qué
- Ejecutar el spike en Android e iPhone reales y registrar mediciones (batería/h, RAM, CPU, almacenamiento/viaje, error vs. referencia). **Por qué:** no hay dispositivos en este entorno; el usuario los probará.
- Fijar los presupuestos de recursos (RNF-015) a partir de datos medidos. **Por qué:** la regla 2 prohíbe inventar presupuestos.
- Confirmar viabilidad de segundo plano en iOS o documentar alternativa. **Por qué:** depende de hardware y políticas de App Store.

---

## Fases 1–9

**Estado:** No iniciadas (bloqueadas por Fase 0).

- Fase 1 (base Flutter y pantalla única) está registrada como issue y bloqueada hasta cerrar Fase 0 y obtener aprobación explícita.
- Las fases 2–9 tienen su plan en `docs/phases/` pero no se ha implementado código de producto.

---

## Software instalado en este entorno

- Flutter 3.50.2 (stable) + Dart 3.14.2 + DevTools (clonado en `C:/Users/ulate/flutter`).
- Verificado: `flutter analyze` y `dart format` sobre el spike (verde).
- Pendiente: Android SDK (para `flutter build apk`) y Chrome (para web); el usuario gestionará Android/iOS.
- No se hizo push a GitHub (requiere autorización explícita).

---

## Próxima acción recomendada

1. Ejecutar el spike en dispositivos reales y completar `docs/spikes/GPS_SPIKE_REPORT.md`.
2. Cerrar la investigación legal (norma técnica CTP, metodología ARESEP) y registrar hallazgos.
3. Obtener aprobación explícita para iniciar la Fase 1.
