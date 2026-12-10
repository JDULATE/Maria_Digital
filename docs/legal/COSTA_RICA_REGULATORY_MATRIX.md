# Matriz regulatoria — Costa Rica (María Digital)

**Versión:** 1.1 · **Fecha de corte:** 10 de diciembre de 2026 · **Estado:** Fase 0A completada (documentación) — investigación legal verificada

Base de ingeniería, no asesoría legal. Fuentes: ver `docs/legal/SOURCES.md`.
Etiqueta de las compilaciones hasta tener confirmación escrita de CTP/ARESEP: **prototipo / informativo / no sustituye el taxímetro oficial autorizado**.

## 1. Mapa de normas aplicables

| Norma (ID) | Tema | Relevancia para María Digital | Estado |
|---|---|---|---|
| Ley 7969 (S-01, S-02) | Servicio público de taxi; tarifas; taxímetro | Define taxímetro como sistema de medición autorizado por el CTP; tarifa máxima; negociación de precio menor | VIGENTE |
| Decreto 45284-MOPT (S-06) | Reglamento a la Ley 7969 | Marco técnico/operativo; art. 5 inc. 9 y art. 57 → norma técnica del CTP (plazo hasta 12/12/2026) | VIGENTE |
| Norma técnica CTP (S-10) | Mecanismos de control, supervisión y fiscalización | **Puerta regulatoria.** Define si una app GPS de tercero puede ser taxímetro. Plazo legal vence 12/12/2026. No verificada publicada a 10/12/2026. | PENDIENTE (puerta regulatoria) |
| Ley 9078 (S-03) | Tránsito; taxímetro (art. 2 def. 116; art. 35 inc. g) | Requisitos de taxímetro en vehículos. Texto consolidado verificado en SINALEVI/PGR. | VIGENTE (verificado) |
| Ley 8968 (S-04) | Protección de datos personales | Historiales de ubicación = datos personales; consentimiento, minimización, retención (máx. 10 años). Verificado en SINALEVI/PGR y PRODHAB. | VIGENTE (verificado) |
| Decreto 39409-MEIC (S-07) | Derogó RTCR 20:2001 | **No citar RTCR 20:2001 como norma vigente** | VIGENTE (derogatoria) |
| Resolución ARESEP RE-0139-IT-2026 (S-11) | Tarifas taxi regular y aeropuerto | Valores de referencia (banderazo, variable, demora). Verificada en ARESEP oficial 09/12/2026. | VIGENTE (verificada) |
| Metodologías ARESEP (S-12, S-13) | Fórmula tarifaria | Fuente de la fórmula: banderazo = primer km; variable = km adicional; demora (velocidad < frontera); redondeo. Enlaces verificados en ARESEP. | VIGENTE (verificada) |
| ARESEP redondeo (S-14) | Retiro de monedas de ₡5 | Redondeo al múltiplo de ₡10 más cercano a partir del 01/07/2026. Verificado Boletín 25-2026. | VIGENTE (verificado) |
| BCCR (S-15) | Retiro de monedas de ₡5 | Base de la política de redondeo | VIGENTE |

## 2. Artículos clave de la Ley 7969

- **Art. 2** — El transporte remunerado de personas en modalidad taxi es servicio público, explotado por concesión administrativa.
- **Art. 29** — Concesiones por 10 años; vehículo taxi nuevo o máximo 6 años; exoneración parcial cada 4 años.
- **Art. 48/49** — Condiciones personales del concesionario (conducir personalmente, jornada de 8 h).
- **Art. 51** — Características y condiciones de los vehículos se determinan por reglamento (color, dispositivos internos/externos, características técnicas del equipo que asegure la aplicación del régimen tarifario).
- **Art. 57** — Fijación y aprobación: el CTP solicita; ARESEP aprueba/imprueba/modifica con base en estudios.
- **Art. 58** — Cambios de tarifas: prestadores, usuarios y entidades con facultades pueden solicitar cambios razonados con estudios técnicos.
- **Art. 59 (reformado 2022)** — Control de tarifas: todo concesionario debe proveer el vehículo de un sistema de medición en perfecto estado de funcionamiento que permita al usuario saber con exactitud la suma por pagar según la distancia reconocida; el sistema debe ser autorizado por el CTP y revisado periódicamente. La reforma de 2022 (La Gaceta 01/06/2022) permite que ARESEP implemente una aplicación que sustituya el taxímetro tradicional por uno virtual y permite negociar un precio menor al del taxímetro antes del servicio. **No es autorización automática para cualquier app privada.**

## 3. Puertas regulatorias (bloqueadores)

1. **Norma técnica del CTP (S-10):** pendiente de verificación de publicación. Plazo legal hasta 12/12/2026. Mientras no exista, la app es prototipo/informativo.
2. **Vía de aprobación de una app GPS de tercero como taxímetro:** no confirmada por escrito. La propuesta de la UTC (ago/2026) de taxímetro digital requiere cambios legales y no está implementada.
3. **Requisitos metrológicos:** verificación, control de software, pantalla, precintado, auditoría y actualización de tarifas — por confirmar con CTP/ARESEP.
4. **Confirmación de si una solución solo con teléfono puede cumplir las mediciones exigidas** — por confirmar.

## 4. Obligaciones de protección de datos (Ley 8968)

- La ubicación es dato personal. Finalidad, transparencia, consentimiento cuando corresponda, minimización, seguridad, retención limitada y derechos del titular.
- En María Digital: ubicación permanece local por defecto; sin recolección de identidad del pasajero; perfil de conductor opcional y local; permisos solo cuando se necesitan; exportación y borrado explícitos; cifrado si viable.
- Retención: definir política (Fase 9); sujetos a obligaciones legales de retención.

## 5. Tarifas de referencia (RE-0139-IT-2026, vigente desde 27/10/2026)

| Base / tipo | Banderazo (₡) | Variable (₡/km) | Demora (₡/h) |
|---|---:|---:|---:|
| Regular / sedán | 870 | 870 | 3.630 |
| Regular / adaptado | 780 | 780 | 3.880 |
| Regular / rural | 960 | 960 | 3.920 |
| Aeropuerto / sedán | 750 | 750 | 3.810 |
| Aeropuerto / microbús | 750 | 750 | 4.060 |

**Banderazo = primer kilómetro.** La tarifa banderazo cubre un viaje de un kilómetro o menos. La tarifa variable se aplica a los kilómetros **adicionales** al primer kilómetro.

**Demora:** se aplica cuando el vehículo circula por debajo de la velocidad frontera (históricamente ~12 km/h). Es excluyente con la tarifa variable por distancia: no se aplican simultáneamente (fórmula dual de la metodología RE-0207-JD-2021).

**Redondeo:** a partir del 01/07/2026, al múltiplo de ₡10 más cercano (moneda de menor denominación disponible tras retiro de ₡5 por BCCR). Se aplica a partir de los resultados tarifarios originales sin redondeo (Boletín 25-2026, 26/06/2026).

**Nota de vigilancia:** valores de prensa de mayo/2026 (Tico Times) muestran sedán regular ₡840, rural ₡930, adaptado ₡755, aeropuerto sedán ₡730 — difieren de RE-0139-IT-2026. Verificar contra la resolución vigente actual antes de uso productivo; ARESEP actualiza semestralmente.

## 6. Reglas de ingeniería derivadas

1. **No promover la app como certificada/homologada/aprobada/legalmente equivalente.**
2. **No indicar a ningún taxista que deje de usar el equipo exigido por ley.**
3. **Mantener el motor tarifario y la configuración regulatoria modulares** para adoptar una futura norma técnica sin reescribir el núcleo GPS.
4. **Paquetes tarifarios versionados** con vigencia, autoridad y resolución de origen, checksum y `roundingPolicy`. Viaje toma instantánea al iniciar.
5. **Sin llamadas HTTP ocultas;** auditoría de red en CI.
6. **Etiquetar paquetes experimentales como DEMO / NO OFICIAL** si la fórmula legal no está validada.
7. **Sin GPS fuera de un viaje activo.**

## 7. Riesgos legales registrados

| Riesgo | Mitigación |
|---|---|
| App presentada como taxímetro oficial sin autorización | Etiquetado prototipo/informativo; revisión legal antes de piloto |
| Fórmula tarifaria incorrecta (banderazo/primer km) | Leer metodología completa; pruebas con valores oficiales; revisión legal |
| Política de redondeo mal implementada | Tomar `roundingPolicy` del paquete; pruebas de borde con importes no múltiplos de ₡10 |
| Uso de RTCR 20:2001 (derogado) | No citar; verificar norma técnica actual del CTP |
| Datos de ubicación (Ley 8968) | Minimización, local por defecto, borrado explícito |
| GPS falso no detectable | No prometer invulnerabilidad; detectar señales, conservar evidencia, explicar limitaciones |
| Dependencia de red en el núcleo | Auditoría de red; sin HTTP oculto |

## 8. Acciones de Fase 0A — estado de cierre (10/12/2026)

| Ítem | Estado | Evidencia / notas |
|---|---|---|
| Verificar publicación de la norma técnica del CTP (S-10) y registrar respuesta a la consulta del propietario | **PENDIENTE** | Plazo legal hasta 12/12/2026. No verificada publicada a 10/12/2026. Consulta del propietario pendiente de respuesta. Seguir verificando en ctp.go.cr y La Gaceta. |
| Leer la metodología ARESEP completa (S-12, S-13) y documentar la fórmula exacta con fuentes | **CERRADO** | Enlaces verificados en ARESEP. Fórmula documentada en SOURCES.md (notas de verificación): banderazo = primer km; variable = km adicional; demora = velocidad < frontera; redondeo = múltiplo de ₡10 desde 01/07/2026. |
| Revisar texto consolidado de la Ley 9078 (arts. 2 def. 116, 35 inc. g) | **CERRADO** | Verificado en SINALEVI/PGR: def. 116 y art. 35 inc. g. |
| Revisar obligaciones de la Ley 8968 aplicables a historiales de ubicación | **CERRADO** | Verificado en SINALEVI/PGR y PRODHAB: consentimiento informado (Art. 5), autodeterminación informativa (Art. 4), retención máx. 10 años. |
| Confirmar reglas actuales de ubicación en segundo plano Android/iOS | **CERRADO** | Verificado en developer.android.com (Android 12/14 FG service, FOREGROUND_SERVICE_LOCATION) y documentación de plataforma iOS (UIBackgroundModes, allowsBackgroundLocationUpdates). Documentado en SOURCES.md. |
| Crear ADRs (ver `docs/architecture/ADR/`) | **CERRADO** | ADR-0001..0008 ya existen (Flutter, GPS, almacenamiento/integridad, tarifas, trazo/mapa, muestreo/recursos, actualización offline, cifrado). |
| Matriz de dispositivos de referencia (ver `docs/testing/DEVICE_MATRIX.md`) | **EXISTENTE** | `docs/testing/DEVICE_MATRIX.md` ya está creado. Pendiente de llenar con dispositivos reales en Fase 0B. |

## Criterios de salida Fase 0A (ver FASE_0A.md)

- Ningún bloqueador oculto: **cumplido** (todos los ítems identificados; el único abierto es la norma técnica CTP, registrada como puerta regulatoria).
- Estado legal y de la norma técnica del CTP registrados: **cumplido** (S-10 marcada PENDIENTE con plazo hasta 12/12/2026).
- Fuente de la fórmula tarifaria identificada: **cumplido** (S-12/S-13, RE-0207-JD-2021; documentado en SOURCES.md).
- Ninguna dependencia de nube seleccionada: **cumplido** (DEPENDENCY_SELECTION.md prohíbe Supabase/Firebase/backend).
