# ADR-0004 — Motor tarifario y paquetes tarifarios

**Estado:** Aceptado (Fase 0A) — fórmula productiva pendiente de lectura de metodología
**Fecha:** 9 de diciembre de 2026

## Contexto

La tarifa debe calcularse localmente, de forma determinista, con aritmética exacta, a partir de un paquete tarifario versionado. La fórmula oficial sale de la metodología ARESEP; no se inventa.

## Decisión

- **Motor en Dart puro**, independiente de la UI, totalmente probado.
- **Aritmética en enteros o punto fijo**, nunca `double` para dinero.
- **Paquete tarifario como datos**: ID y versión; jurisdicción; base/modalidad; tipo de vehículo; vigencia desde/hasta; autoridad y resolución de origen; banderazo (primer km); tarifa variable por km adicional; tarifa de demora; condiciones de cambio entre distancia y tiempo; `roundingPolicy` e incrementos; moneda (CRC); firma/checksum con estado de verificación.
- **Instantánea del paquete al iniciar el viaje**: importaciones posteriores no alteran viajes activos ni finalizados.
- **Vigencia visible en UI**: vigente / vencido / demo.
- **Paquete vencido o fecha del dispositivo dudosa**: no presentar como vigente; permitir viajes de prueba/demo; etiquetar DEMO/NO OFICIAL; permitir importar actualización verificada con conectividad.
- **Redondeo**: tomar de `roundingPolicy` del paquete (tras retiro de monedas de ₡5: múltiplo de ₡10 más cercano). No asumir regla en código.
- **Banderazo = primer kilómetro; tarifa variable = km adicional** (confirmar en metodología oficial antes de productivo).
- Importación offline de paquetes (iniciada por el usuario, fuera de viaje).

## Consecuencias

- Cada fórmula mapea a una fuente oficial citada (SOURCES.md).
- Sin importes fijos en UI ni lógica.
- Mismos datos → mismo resultado (determinismo verificable).
- Paquetes experimentales rotulados DEMO / NO OFICIAL.

## Supuestos / pendientes

- Leer la metodología ARESEP completa (S-12, S-13) y registrar la fórmula exacta con fuentes antes de Fase 3.
- Confirmar condiciones de cobro por distancia y demora y el cambio entre ambas.
- Confirmar categorías y bases aplicables.
- Revisión legal antes de presentar un monto como oficial.
- Consulta a CTP/ARESEP sobre vía de aprobación (Fase 8).

## Actualización 14/12/2026 — Medidor acumulativo (FareMeter)

El propietario confirmó el funcionamiento de la maría: el valor del viaje se acumula desde cero; el mínimo (banderazo) es un piso; el medidor solo sube cuando el acumulado lo supera. En cada tramo se cobra una sola cosa: distancia (a la tarifa por km) si va a o sobre la velocidad frontera, o tiempo (a la tarifa por hora) si va por debajo. Implementado en `packages/fare_engine/lib/src/fare_meter.dart` con aritmética entera (mm y ms). El cálculo anterior (`FareEngine`: banderazo + km adicionales + demora sumada) queda solo como referencia y la app ya no lo usa.

**Pendiente:** confirmar la equivalencia exacta con la metodología ARESEP S-12/S-13 y revisión legal (brecha G-10). Se desconoce si la regla oficial de la mitad (₡5) redondea hacia arriba; hoy se redondea hacia arriba.
