# Notas de versión — BORRADOR

**Versión:** [0.1.0+1 según `app/pubspec.yaml` — confirmar] · **Fecha:** PENDIENTE · **Estado:** no publicada. Revisar legalmente antes de publicar.

## Estado legal (leer primero)

María Digital es un **prototipo / herramienta informativa**. **No es un taxímetro oficial, no está certificada, homologada ni aprobada por el CTP o la ARESEP, y no sustituye el taxímetro oficial autorizado.** No se debe dejar de usar el equipo que la ley exige. El importe mostrado es una referencia calculada con las tarifas indicadas en cada recibo. La norma técnica del CTP sobre mecanismos de control está pendiente de verificación/respuesta (ver `docs/legal/`).

## Qué hace esta versión

[Completar con lo implementado y verificado al momento del lanzamiento. Al redactar este borrador, según `progreso.md`: motor tarifario con valores de RE-0139-IT-2026 y redondeo al múltiplo de ₡10; módulos de GPS, integridad (cadena SHA-256) y dominio del viaje; dibujo del recorrido sobre lienzo simple y perfil/historial/recibos aún pendientes. Confirmar el estado real.]

- Mide distancia y tiempo con el GPS del teléfono **solo durante un viaje activo**.
- Calcula un importe de referencia con el paquete tarifario vigente (banderazo = primer kilómetro; kilómetros adicionales; demora por baja velocidad; redondeo).
- Funciona **sin Internet**; no tiene cuentas, analítica, telemetría ni publicidad.
- Guarda todo localmente; permite exportar y borrar (confirmar disponibilidad).
- Alertas de anomalía: son motivo de revisión, **no prueba de fraude**.

## Privacidad y permisos

- Solo ubicación mientras la app está en uso durante un viaje. Detalle: `PERMISSIONS_DECLARATION.md`, `PRIVACY_NOTICE_DRAFT.md`.
- Los datos no salen del dispositivo.

## Tarifas

Paquete tarifario: [resolución, fecha de vigencia, versión y checksum — completar]. Verifique siempre con la resolución oficial vigente de la ARESEP. Los paquetes no validados se marcan DEMO / NO OFICIAL.

## Limitaciones conocidas

- No es un instrumento metrológico verificado ni precintado; un teléfono no sustituye un taxímetro autorizado.
- La precisión del GPS depende del teléfono, el montaje, el clima y el entorno (túneles, edificios, montaña, zonas rurales). **La envolvente de error medida en campo: PENDIENTE — requiere dispositivo real**; los umbrales de comparación 3/5/10 % y el piso absoluto son **provisionales**.
- Consumo de batería y recursos: **no medidos aún** (PENDIENTE — requiere dispositivo real). No se publica ninguna cifra hasta medirla.
- La cadena SHA-256 local detecta cambios en el registro, pero no es un sello de tiempo de un tercero ni garantiza que un registro sea infalsificable. Falsear el GPS no puede descartarse por completo.
- La hora y fecha del dispositivo pueden ser alteradas por el usuario.
- La compilación iOS no se ha verificado desde Windows [actualizar si se verificó en macOS].
- Sin mapa base: el recorrido se dibuja en un lienzo simple.
- Tarifas posiblemente desactualizadas si no se actualiza la app (ver `TARIFF_UPDATE_POLICY.md`).

## Verificaciones realizadas

[Completar solo con evidencia: comandos y resultados exactos, p. ej. `flutter analyze`, `flutter test`, fecha y versión de Flutter. No incluir resultados no ejecutados.]

## Cómo reportar problemas

[Canal de contacto — DECIDIR. No se recolectan reportes automáticos; los informes son voluntarios y no deben incluir datos de ubicación personales.]
