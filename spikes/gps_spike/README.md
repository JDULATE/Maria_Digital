# Spike GPS — María Digital (Fase 0B)

App mínima y desechable para el spike técnico GPS. **No es la app definitiva.**

## Propósito

Registrar muestras GPS con hora monotónica, precisión y velocidad, sin red, en Android e iPhone reales, para medir exactitud y consumo.

## Requisitos

- Flutter estable instalado.
- Dispositivos reales Android e iOS (no emuladores para mediciones de consumo).

## Ejecución

```bash
cd spikes/gps_spike
flutter pub get
flutter run
```

## Mediciones a realizar

Ver `docs/spikes/GPS_SPIKE_REPORT.md` y `docs/testing/DEVICE_MATRIX.md`.

## Notas

- Las versiones de dependencias deben verificarse contra pub.dev antes de usar; este spike usa restricciones abiertas solo para exploración.
- Sin llamadas de red. Verificar con auditoría de red.
- Exportar CSV de muestras para análisis offline.
