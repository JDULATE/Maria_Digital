# María Digital

Taxímetro GPS para Android e iOS (Flutter), offline-first, mínimo consumo de recursos, Costa Rica.

**Estado:** Fase 0 (0A + 0B) en curso. Prototipo / informativo — no sustituye el taxímetro oficial autorizado.

## Documentación

- `AGENTS.md` — reglas del proyecto.
- `docs/masterprompt.md` — guía maestra por fases.
- `docs/phases/` — fases 0A–9.
- `docs/legal/` — matriz regulatoria y fuentes.
- `docs/architecture/` — visión general, ADRs, selección de dependencias.
- `docs/testing/` — matriz de dispositivos, estrategia, medición de rendimiento.
- `docs/spikes/` — informe del spike GPS.

## Estructura objetivo

Ver `docs/masterprompt.md` sección 2.1. Los módulos de código (`app/`, `packages/`) se crean cuando llegue su fase.

## Reglas no negociables

Ver `AGENTS.md`. En resumen: sin Internet en el núcleo, sin backend, sin QR/Bluetooth/sync, nada editable, dinero en enteros/punto fijo, un solo motor GPS y tarifario, etiqueta prototipo/informativo.

## Licencia

Pendiente de definir (Fase 9).
