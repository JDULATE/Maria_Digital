# ADR-0003 — Base de datos local, cadena de integridad y cifrado

**Estado:** Aceptado (Fase 0A)
**Fecha:** 9 de diciembre de 2026

## Contexto

Datos de viajes, muestras y eventos deben persistir localmente, ser verificables y respetar privacidad, con mínimo consumo.

## Decisión

- **SQLite** para datos locales (viajes, muestras, eventos, historial).
- Escrituras agrupadas en transacciones; sin crecimiento no acotado de memoria.
- **Cadena de integridad local SHA-256**: serialización canónica documentada (reglas de JSON/CBOR, precisión numérica, codificación y versión), incluye ID de viaje, secuencia, tipo de evento, marca de tiempo, contenido y hash previo; `SHA-256(registroCanónico || hashPrevio)`. Persistir registro y hash en una transacción. Verificar al cargar y al exportar. Si falla → marcar viaje como integridad fallida; **nunca reparar ni reescribir la evidencia en silencio**.
- **Cifrado de BD**: solo si la revisión de seguridad lo justifica y su costo en recursos es aceptable; decisión diferida a Fase 2/8.
- **Claves** en Android Keystore / Apple Keychain solo donde haga falta; nunca en el código.
- Exportación y borrado explícitos, sujetos a obligaciones legales de retención.

## Consecuencias

- La cadena detecta ediciones accidentales/simples, pero **no** es sello de tiempo de tercero ni protege contra quien controla todo el dispositivo.
- Sin SDKs de analítica ni publicidad; sin subida oculta de ubicaciones.
- Migraciones de BD deben tener pruebas.

## Alternativas consideradas

- Isar/Hive: descartados por madurez y control transaccional; SQLite es estándar y auditado.
- Cifrado por defecto: descartado hasta medir costo (regla 2).
