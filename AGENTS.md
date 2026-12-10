# AGENTS.md — María Digital

Taxímetro GPS para Android e iOS (Flutter), **offline-first**, mínimo consumo de recursos, Costa Rica.
Repo: https://github.com/JDULATE/Maria_Digital · ERS: `docs/ERS_Maria_Digital.docx` (v1.1) · Referencia completa: `docs/masterprompt.md` · Fases: `docs/phases/`

## Reglas no negociables
1. **Sin Internet en el núcleo.** Prohibido backend, Supabase/Firebase, login remoto, analytics, telemetría, push, APIs de mapas o geocodificación remotos. Sin llamadas HTTP ocultas.
2. **Mínimo de recursos.** Sin GPS fuera de un viaje activo. Justifica cada dependencia y cada tarea en segundo plano. Los presupuestos se fijan con mediciones reales, no se inventan.
3. **Una sola app.** Sin perfiles de permisos conductor/pasajero. Uso invitado primero; el perfil de conductor es local y opcional.
4. **Sin QR, Bluetooth, sincronización ni emparejamiento.** Cada persona mide en su teléfono. La comparación es manual (pantalla de comparación con datos introducidos a mano que no alteran viajes propios).
5. **Nada editable:** distancia, tiempo, ruta, tarifa aplicada ni total.
6. **Un solo motor** de GPS y de tarifas para todos. Dominio en Dart puro, sin imports de UI, plugins, SQLite ni mapas.
7. **Dinero en enteros o punto fijo**, nunca `double`. Tarifa fijada al iniciar el viaje. Importes y reglas de redondeo salen del paquete tarifario, no del código.
8. **No inventar** fórmulas, normas, APIs ni versiones. La fórmula tarifaria sale de la metodología oficial de ARESEP; el redondeo tiene en cuenta el retiro de la moneda de ₡5.
9. **No prometer invulnerabilidad.** Una anomalía es motivo de revisión, no prueba de fraude. SHA-256 local no es sello de tiempo de terceros.
10. **No declarar la app oficial, certificada ni sustituto legal** de la maría física hasta tener confirmación escrita de CTP/ARESEP. Etiqueta: prototipo / informativo.
11. Recorrido dibujado en **lienzo simple** (sin mapa base). El mapa offline es opcional y solo si su costo medido es aceptable.

## Protocolo de trabajo
1. Indica la fase y el resultado buscado. Lee `docs/phases/FASE_<x>.md` y las secciones relevantes del ERS.
2. Inspecciona el repo y la rama antes de cambiar nada. No sobrescribas trabajo existente.
3. Cambio coherente más pequeño; commits tipo `feat(gps): ...`, `test(fare): ...`, `docs(legal): ...`.
4. Ejecuta pruebas, formato y análisis (`dart format`, `flutter analyze`, `flutter test`). **Nunca falsees resultados ni digas que algo compiló si no se ejecutó.** No debilites ni borres pruebas para poner el CI en verde.
5. Revisa el diff: sin secretos, sin llamadas de red, sin licencias dudosas.
6. No hagas push a `main` ni borres ramas/archivos sin autorización.
7. Ambigüedad: registra el supuesto; pregunta solo si bloquea; si no, elige lo más simple y reversible y documéntalo como ADR.
8. Fuentes legales: solo oficiales (La Gaceta, PGR/SINALEVI, CTP, MOPT, ARESEP, PRODHAB, BCCR), con fecha y URL. Un fragmento de buscador no es verificación.
9. Informa con evidencia: qué existía, qué cambió, qué se verificó, qué sigue incierto, comandos ejecutados y resultado exacto.

## Estado actual
- Fases 0A (legal/metodológica) y 0B (spike GPS en dispositivos reales) en paralelo. **No empieces la Fase 1 sin aprobación explícita.**
- Pendiente: respuesta a la consulta sobre la norma técnica del CTP (Decreto 45284-MOPT, plazo 12/12/2026). Al recibirla, registrarla como issue/ADR y actualizar la matriz legal.

## Definición de terminado
Cumple el ERS; pruebas acordes al riesgo; formato y análisis limpios; funciona sin Internet si es núcleo; sin trabajo innecesario en segundo plano; UI accesible con estados de fallo claros; privacidad local; documentación actualizada; sin secretos; limitaciones explícitas; evidencia adjunta. Pasar las pruebas no equivale a autorización regulatoria.
