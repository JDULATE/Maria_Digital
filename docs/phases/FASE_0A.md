# FASE 0A — Auditoría del repositorio, descubrimiento legal y metodológico

> Leer junto con `AGENTS.md`. Referencia completa: `docs/masterprompt.md`. Criterios de salida obligatorios antes de avanzar.

**Objetivo:** entender el repositorio, validar la ley vigente y definir riesgos.

Tareas:
1. Inspeccionar repositorio, ramas, README, código y CI actuales.
2. Crear o confirmar `docs/ERS_Maria_Digital.docx` (v1.1) y este masterprompt.
3. Crear la matriz regulatoria y el registro de fuentes.
4. Revisar el texto consolidado vigente de la Ley 7969, arts. 58–59.
5. Revisar el Decreto 45284-MOPT y determinar si el CTP publicó la norma técnica del art. 5(9)/57, incluyendo la respuesta a la consulta del propietario.
6. Revisar los requisitos de taxímetro de la Ley 9078.
7. Revisar las obligaciones de la Ley 8968.
8. Revisar las resoluciones tarifarias vigentes y **la metodología completa**, incluido banderazo/primer kilómetro, demora y **política de redondeo tras el retiro de la moneda de ₡5**.
9. Confirmar las reglas actuales de ubicación en segundo plano de Android e iOS.
10. Crear los ADR (Architecture Decision Records) para: Flutter, GPS, base de datos, cifrado, muestreo, trazo/mapa y actualización offline de tarifas.
11. Crear la matriz de dispositivos de referencia (Android gama baja y media, Android reciente, iPhone antiguo soportado e iPhone reciente) y el método de medición de rendimiento.

Entregables: `docs/legal/COSTA_RICA_REGULATORY_MATRIX.md`, `docs/legal/SOURCES.md`, `docs/architecture/SYSTEM_OVERVIEW.md`, conjunto de ADR, issues de dudas sin resolver, informe de selección de dependencias y plan de pruebas de rendimiento.

Criterios de salida: ningún bloqueador oculto; estado legal y de la norma técnica del CTP registrados; fuente de la fórmula tarifaria identificada; ninguna dependencia de nube seleccionada.
