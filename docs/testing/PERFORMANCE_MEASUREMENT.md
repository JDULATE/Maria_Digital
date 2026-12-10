# Método de medición de rendimiento

**Versión:** 1.1 · **Fecha:** 9 de diciembre de 2026

Los presupuestos se fijan con mediciones reales (regla 2). Este documento define cómo medir.

## Métricas

- Solicitudes de ubicación sin viaje activo = 0.
- Solicitudes de red durante un viaje offline = 0.
- Crecimiento de memoria no acotado = no permitido.
- Almacenamiento por viaje (muestras + eventos + recibos) en KB.
- CPU promedio y pico durante un viaje.
- Batería por hora de viaje activo (pantalla encendida y apagada).
- Tamaño instalado de la app (APK/IPA).
- Tiempo de arranque en frío.
- Sin animación continua ni wakelocks innecesarios.

## Herramientas

- Android: Android Studio Profiler (CPU, memoria, energía), `adb shell dumpsys`, battery historian si disponible.
- iOS: Instruments (Time Profiler, Allocations, Energy Log) en Xcode (requiere macOS).
- Mediciones de batería: rutas repetibles de duración fija (p. ej. 60 min) con batería inicial conocida, sin otras apps.

## Protocolo

1. Definir ruta de referencia (distancia conocida, condiciones documentadas).
2. Preparar dispositivo: batería 100%, brillo fijo, modo avión opcional para viaje offline, sin otras apps.
3. Iniciar viaje, registrar hora. Correr la ruta. Finalizar. Exportar muestras.
4. Registrar: modelo, SO, clima, obstrucciones, precisión, distancia calculada, batería final, temperatura.
5. Repetir con varios dispositivos y frecuencias de muestreo.
6. Comparar distancia calculada vs. referencia y entre dispositivos.
7. Ajustar muestreo con evidencia; documentar cambios.

## Criterios de salida (Fase 7)

- Informe de campo versionado en `docs/spikes/` o `docs/testing/`.
- Envolvente de error documentada.
- Consumo medido en Android e iOS.
- Sin defectos críticos de caída o pérdida de datos.
- Umbrales 3/5/10 % y piso absoluto validados o explícitamente provisionales.

## Limitaciones

- Mediciones iOS requieren macOS/Xcode; desde Windows no se pueden ejecutar. Documentar, no afirmar.
- Sin dispositivos reales, no se cierra la Fase 0B.
