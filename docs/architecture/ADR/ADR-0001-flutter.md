# ADR-0001 — Framework: Flutter (Android e iOS)

**Estado:** Aceptado (Fase 0A)
**Fecha:** 9 de diciembre de 2026

## Contexto

Se necesita una sola app para Android e iOS, offline-first, con mínimo consumo de recursos, trazo propio y motor de dominio en Dart puro. Se evalúan frameworks multiplataforma.

## Decisión

Usar **Flutter estable + Dart**.

## Justificación

- Una sola base de código para Android e iOS (regla 3: una sola app).
- Dominio en Dart puro, sin imports de UI/plugins/SQLite/mapas, testeable con muestras sintéticas.
- Renderizado propio (CustomPainter) para el trazo, sin motor de mapas.
- Ecosistema maduro para ubicación, SQLite y criptografía local.
- UI accesible con controles grandes y estados claros.

## Consecuencias

- Las compilaciones iOS requieren macOS/Xcode; en Windows solo se puede verificar Android. Documentar esta limitación (no afirmar éxito de build iOS desde Windows).
- Dependencia del plugin de ubicación: elegir uno mantenido o un canal de plataforma auditado (ver ADR-0002).
- Tamaño del binario base debe mantenerse pequeño; mapas son descarga opcional.

## Alternativas consideradas

- React Native: mayor consumo de memoria y puente nativo; menos control fino del renderizado. Descartado.
- Kotlin Multiplatform + SwiftUI: dos stacks de UI; mayor costo de mantenimiento. Descartado para MVP.
- Nativo puro (Kotlin/Swift): duplicación de lógica. Descartado.

## Supuestos

- Flutter estable disponible en el entorno de desarrollo. Verificar versión antes de fijar (no inventar versión).
