# Estrategia de pruebas — María Digital

**Versión:** 1.1 · **Fecha:** 9 de diciembre de 2026

## Pirámide

1. **Unitarias de dominio** (Dart puro): distancia, tarifa, comparación, máquina de estados, cadena hash.
2. **Repositorio**: transacciones y migraciones SQLite.
3. **Widget**: estados y flujos (inactivo/listo/activo/completado, invitado inicia sin cuenta).
4. **Integración**: permisos GPS y ciclo de vida del viaje.
5. **Plataforma**: ubicación en primer plano Android y segundo plano iOS.
6. **Campo**: exactitud y consumo.

## Principios

- Todo cálculo determinista y verificable con muestras sintéticas.
- Las pruebas con hardware GPS complementan, no reemplazan, las unitarias.
- Cada anomalía detectada debe tener prueba (saltos, jitter, baja precisión, tiempos desordenados, apagón GPS largo).
- La comparación no altera viajes propios (prueba explícita).
- La cadena hash detecta cualquier evento cambiado/borrado/reordenado.

## Comandos típicos (adaptar al proyecto real y registrar)

```bash
flutter --version
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter test integration_test
flutter build apk --debug
flutter build ios --no-codesign
```

## Notas de entorno

- Compilaciones iOS exigen macOS/Xcode compatibles; desde Windows no se puede verificar. Documentar, no afirmar éxito.
- Fase 0B (spike GPS) requiere dispositivos reales; sin ellos no se cierra la fase.
- Presupuestos de rendimiento (RNF-015) se fijan con mediciones reales.

## Criterios de salida por fase

Ver `docs/phases/`. Cada fase debe cumplir sus criterios antes de continuar (excepto 0A y 0B en paralelo).
