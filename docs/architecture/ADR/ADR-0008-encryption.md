# ADR-0008 — Cifrado de datos locales

**Estado:** Diferido (decisión en Fase 2/8)
**Fecha:** 9 de diciembre de 2026

## Contexto

La ubicación es dato personal (Ley 8968). El cifrado de la BD eleva la protección pero tiene costo en rendimiento y fiabilidad.

## Decisión

- **Diferir** la decisión de cifrar la BD hasta la revisión de seguridad (Fase 8).
- Cifrar solo si es viable sin costo inaceptable de rendimiento o fiabilidad.
- Claves en almacenamiento seguro de la plataforma (Keystore/Keychain) solo donde haga falta; nunca en el código.
- Independientemente del cifrado: minimización de datos, local por defecto, borrado explícito, permisos justificados.

## Consecuencias

- La cadena hash y el almacenamiento local se diseñan para funcionar con o sin cifrado.
- La revisión de seguridad (Fase 8) debe evaluar amenazas y costo.

## Supuestos

- Sin cifrado por defecto hasta medición de costo (regla 2).
- Si se cifra, documentar impacto en rendimiento y recuperación.
