# María Digital

Taxímetro GPS para Android e iOS (Flutter), **offline-first**, de bajo consumo, pensado para Costa Rica.

> **Prototipo / informativo.** María Digital **no** es un taxímetro oficial, no está certificado ni aprobado por el CTP, ARESEP o el MOPT, y **no sustituye** la maría física autorizada. Una discrepancia entre dos mediciones **no es prueba de fraude**.

## Qué hace hoy

- Mide el viaje con el GPS del teléfono, **sin Internet** y sin cuenta: distancia, tiempo y calidad de la señal.
- Calcula el importe con un **medidor acumulativo**: el valor del viaje se acumula desde cero (distancia a ₡/km si va sobre la velocidad frontera, tiempo a ₡/hora si va por debajo) y se muestra `max(mínimo, acumulado)`. Un viaje corto paga el mínimo; el medidor solo sube cuando lo supera. Redondeo a múltiplos de ₡10. Todo con aritmética entera, nunca `double` para dinero.
- Dibuja el recorrido en un **lienzo simple** (sin mapa base).
- **Mapa offline opcional**: calles, nombres y recorrido sobre un mapa vectorial de OpenStreetMap leído de disco. Los paquetes de mapa se instalan aparte, no vienen dentro de la app.
- Guarda historial y perfil **solo en el teléfono** (SQLite): recibo reproducible, exportación JSON/CSV por decisión del usuario y borrado explícito.
- **Comparación manual** entre dos personas: se ingresa a mano la distancia de la otra medición; la app clasifica la diferencia (normal / observación / advertencia / discrepancia alta / no concluyente) sin acusar a nadie. Umbrales **provisionales**.
- **Cadena de integridad** SHA-256 por viaje (detecta cambios accidentales; no es un sello de tiempo de terceros).

## Reglas del proyecto

Resumen (completo en [`AGENTS.md`](AGENTS.md)): sin backend, analítica ni APIs de mapas remotas; sin QR/Bluetooth/sincronización; nada editable (distancia, tiempo, ruta, tarifa, total); un solo motor de GPS y de tarifas; dinero en enteros; GPS solo durante un viaje activo; no declarar la app oficial ni certificada.

## Estructura

```
app/                      App Flutter (pantalla única, historial, perfil, comparación, mapa opcional)
packages/
  gps_engine/             Distancia, filtros de calidad, jitter, saltos, vacíos largos (Dart puro)
  fare_engine/            Paquetes tarifarios, redondeo y medidor acumulativo (Dart puro)
  trip_domain/            Máquina de estados y resumen inmutable del viaje
  integrity/              Serialización canónica y cadena SHA-256
  trace_engine/           Simplificación y proyección del trazo (solo dibujo)
  comparison_engine/      Comparación de mediciones y códigos de anomalía
  trip_export/            Recibo, JSON/CSV, filtros de historial, perfil local
docs/                     Arquitectura (ADR), legal, fases, pruebas, publicación
spikes/gps_spike/         Spike desechable de GPS (Fase 0B)
```

## Cómo probarlo

Requisitos: Flutter estable, JDK 17+ y Android SDK (ver `flutter doctor`).

```bash
# Pruebas de cada paquete
cd packages/<paquete> && dart test

# App
cd app
flutter test
flutter run            # con un teléfono Android conectado por USB (depuración USB activa)
```

Guía de pruebas en un teléfono real: [`docs/testing/ANDROID_DEVICE_TEST_GUIDE.md`](docs/testing/ANDROID_DEVICE_TEST_GUIDE.md).

Tamaño de referencia (APK release arm64): ≈ 27,8 MB con la librería del mapa incluida; la versión sin mapa (etiqueta `v0.1-lite`) ≈ 16,7 MB. Los paquetes de mapa (`.pmtiles`) no van en el repositorio ni en la app: se generan con Planetiler desde OpenStreetMap (ver `docs/architecture/ADR/ADR-0005-map-trace.md`) y se instalan aparte.

## Estado por fase

| Fase | Tema | Estado |
|---|---|---|
| 0A | Legal y metodológica | Documentación hecha; **norma técnica del CTP (S-10) pendiente** |
| 0B | Spike GPS en dispositivos | Código listo; mediciones en campo pendientes |
| 1 | Base Flutter, pantalla única | Hecha |
| 2 | Motor GPS y persistencia | Hecha (corregidos defectos de calidad y vacío largo) |
| 3 | Motor tarifario | Hecho; **equivalencia exacta con la metodología ARESEP pendiente de revisión legal** |
| 4 | Trazo / mapa offline | Lienzo simple hecho; mapa offline opcional hecho (instalación de paquetes aún manual) |
| 5 | Perfil, historial, recibos, comparación | Hecha (falta PDF y exportar a archivo compartible) |
| 6 | Integridad y comparación | Hecha en el dominio; falta validación en campo |
| 7 | Rendimiento y campo | Protocolo y plantillas; **sin mediciones** |
| 8 | Regulatoria | Borradores; **consulta al CTP/ARESEP sin enviar** |
| 9 | Publicación | Borradores; sin firma de apps ni licencia definida |

Detalle y pendientes: [`progreso.md`](progreso.md).

## Límites conocidos

- Probado en un solo teléfono Android; **iOS sin probar** (modo de ubicación en segundo plano sin declarar).
- Presupuestos de batería, CPU y memoria **sin medir**; umbrales de comparación **provisionales**.
- El GPS de un teléfono no es un instrumento metrológico certificado; las señales de ubicación simulada son indicios, no pruebas.
- Los datos del mapa son © OpenMapTiles © OpenStreetMap contributors (ODbL); la atribución se muestra en pantalla.

## Documentación

- [`AGENTS.md`](AGENTS.md) — reglas no negociables y protocolo de trabajo
- [`docs/masterprompt.md`](docs/masterprompt.md) — guía maestra
- [`docs/phases/`](docs/phases/) — fases 0A–9
- [`docs/architecture/`](docs/architecture/) — visión general, ADR, modelo de amenazas
- [`docs/legal/`](docs/legal/) — matriz regulatoria, fuentes, plan de brechas, borrador de consulta
- [`docs/testing/`](docs/testing/) — estrategia, matriz de dispositivos, protocolo de campo
- [`docs/release/`](docs/release/) — privacidad, permisos, retención, checklist de publicación

## Licencia

Pendiente de definir (Fase 9).
