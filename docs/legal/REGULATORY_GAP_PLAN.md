# Brechas regulatorias y plan de remediación — Fase 8

**Versión:** 0.1 (BORRADOR) · **Base de la fecha:** estado documentado en `COSTA_RICA_REGULATORY_MATRIX.md` v1.1 (corte 10/12/2026) · **Fuentes:** `SOURCES.md`

> Documento de ingeniería, **no asesoría legal**. Todo ítem marcado "REVISIÓN LEGAL" requiere abogado con experiencia en regulación de transporte y datos personales en Costa Rica. Ninguna afirmación de este documento significa que la app esté aprobada, certificada u homologada.

## 1. Estado declarado del producto

**Prototipo / informativo / no sustituye el taxímetro oficial autorizado.** No se retira el taxímetro físico oficial de ningún taxi salvo autorización expresa y escrita de las autoridades competentes. No se indica a ningún taxista que deje de usar el equipo exigido por ley.

Estado de la norma técnica del CTP (S-10): **PENDIENTE**. A la fecha de corte (10/12/2026) no se había verificado su publicación; el plazo legal indicado en la matriz vence el 12/12/2026. **Acción del dueño/responsable:** volver a verificar en https://ctp.go.cr/ y La Gaceta y registrar el resultado (publicada / no publicada / prorrogada), con fecha y URL, en `SOURCES.md` y en la matriz. Hasta que eso se registre, este plan no asume ningún contenido de la norma.

## 2. Resultado esperado (criterios de salida FASE_8)

1. Vía legal documentada por escrito (respuesta de CTP/ARESEP).
2. Ninguna afirmación de certificación sin respaldo.
3. Brechas con issue y responsable.
4. Si no existe vía de aprobación: el producto permanece como **herramienta informativa de comparación para el consumidor**.

Estado: ninguno cumplido todavía; (1) depende de respuesta externa.

## 3. Registro de brechas

Responsable y n.º de issue: a asignar por el dueño (PENDIENTE). Columna "Fuente" remite a `SOURCES.md`.

| ID | Brecha | Qué se sabe (fuente) | Qué falta | Acción de remediación | Dueño de la acción | Issue | Estado |
|---|---|---|---|---|---|---|---|
| G-01 | Norma técnica del CTP no verificada | S-10: pendiente; Decreto 45284 (S-06) remite a norma técnica | Confirmar publicación y contenido | Verificar fuentes oficiales; si existe, leerla completa y mapear requisitos; si no, preguntar estado en la consulta (ver borrador) | Dueño / responsable legal | PENDIENTE | ABIERTA |
| G-02 | Vía de aprobación de una app GPS de un tercero como taxímetro | Ley 7969 (S-01), reforma de arts. 58-59 de 2022 (S-02), matriz §2: sistema de medición autorizado por el CTP; la reforma permite que ARESEP implemente una aplicación; **no** es autorización automática para apps privadas | Respuesta escrita de CTP/ARESEP | Enviar consulta escrita (`CTP_ARESEP_CONSULTATION_DRAFT.md`) | Dueño + REVISIÓN LEGAL | PENDIENTE | ABIERTA |
| G-03 | Verificación metrológica | Ley 9078 def. 116 describe el taxímetro como instrumento con indicación visible y sellada (S-03) | Qué entidad verifica, con qué ensayos y periodicidad | Preguntar en la consulta; no asumir | Dueño | PENDIENTE | ABIERTA |
| G-04 | Control de software (integridad, versión, auditoría) | Existe cadena hash local (SHA-256) en `packages/integrity`; **no** es sello de tiempo de terceros ni demuestra inviolabilidad | Requisitos oficiales de control de software | Preguntar; documentar la integridad local con sus límites | Dueño / ingeniería | PENDIENTE | ABIERTA |
| G-05 | Pantalla y visibilidad | Ley 9078 def. 116: indicación en lugar visible y sellado | Requisitos de pantalla (tamaño, visibilidad, indicación continua) | Preguntar; una app en teléfono personal no equivale a un instrumento sellado | Dueño | PENDIENTE | ABIERTA |
| G-06 | Precintado / sellado | Ídem; el teléfono no es precintable por el diseño actual | Si se exige precintado y cómo se acreditaría en un teléfono | Preguntar; documentar brecha estructural | Dueño | PENDIENTE | ABIERTA |
| G-07 | Auditoría y trazabilidad ante autoridades | Hay recibo, eventos y cadena hash locales | Formato y custodia exigidos | Preguntar; no inventar formato oficial | Dueño | PENDIENTE | ABIERTA |
| G-08 | Actualización de tarifas | Fuente de valores: RE-0139-IT-2026 (S-11), metodologías (S-12, S-13); ARESEP actualiza semestralmente; discrepancia de prensa (mayo/2026) anotada en matriz | Procedimiento oficial de distribución/actualización permitido | Ver `docs/release/TARIFF_UPDATE_POLICY.md`; preguntar | Dueño | PENDIENTE | ABIERTA |
| G-09 | Capacidad de un teléfono solo para cumplir las mediciones exigidas | Mediciones de campo (Fase 7) aún no ejecutadas | Datos de campo + requisitos oficiales | Completar Fase 7; contrastar con requisitos cuando existan | Dueño / ingeniería | PENDIENTE | ABIERTA |
| G-10 | Redondeo y fórmula tarifaria | S-12, S-13, S-14: banderazo = primer km; variable = km adicional; demora excluyente; redondeo al múltiplo de ₡10 desde 01/07/2026 | Revisión legal de la implementación | Pruebas con valores oficiales; REVISIÓN LEGAL de la fórmula implementada | Ingeniería + REVISIÓN LEGAL | PENDIENTE | ABIERTA |
| G-11 | Datos personales | Ley 8968 (S-04): arts. 4 y 5 verificados (autodeterminación, consentimiento informado); retención máx. 10 años salvo ley especial | Qué obligaciones adicionales aplican (p. ej., inscripción de bases de datos): **no verificado en SOURCES.md** | REVISIÓN LEGAL; ver `docs/release/PRIVACY_NOTICE_DRAFT.md` | Dueño + REVISIÓN LEGAL | PENDIENTE | ABIERTA |
| G-12 | Revisión legal profesional vigente de Leyes 7969, 9078, Decreto 45284 y resoluciones ARESEP | Matriz es investigación de ingeniería | Opinión legal escrita | Contratar/solicitar revisión legal | Dueño | PENDIENTE | ABIERTA |
| G-13 | Comunicación y etiquetado | Regla AGENTS.md 10 | Revisión de textos en tienda/UI/sitio | Revisar toda copia de marketing contra la lista de §6 | Dueño | PENDIENTE | ABIERTA |

## 4. Plan de remediación por etapas

**Etapa 0 — inmediata (sin dependencia externa)**
1. Verificar S-10 y registrar el resultado fechado (G-01).
2. Asignar responsable e issue a cada brecha G-01…G-13.
3. Auditar toda la UI y los textos de tienda contra la lista de afirmaciones prohibidas (§6).

**Etapa 1 — consulta**
4. Revisión legal profesional del borrador de consulta; enviarla por canal oficial de CTP y ARESEP; guardar acuse de recibo con fecha.
5. Registrar la respuesta (o su ausencia) como issue/ADR y actualizar la matriz (AGENTS.md "Estado actual").

**Etapa 2 — según la respuesta**
- *Existe vía de aprobación:* levantar requisitos específicos; abrir issues por requisito; evaluar viabilidad técnica en teléfono; planificar ensayos con la entidad que corresponda. No hay piloto en taxis en servicio sin autorización escrita.
- *No existe vía / no hay respuesta / la vía exige hardware dedicado:* el producto permanece como **herramienta informativa de comparación para el consumidor**: textos y funciones se alinean con esa descripción; se documenta el cierre de Fase 8 con esa conclusión.
- *Respuesta ambigua:* solicitar aclaración por escrito; no interpretar a favor.

**Etapa 3 — continuo**
6. Vigilar cambios de norma técnica, tarifas ARESEP (semestrales) y reformas legales; actualizar `SOURCES.md`.

## 5. Lo que NO debe hacerse

- No retirar ni sugerir retirar el taxímetro físico oficial.
- No iniciar pilotos pagados en servicio público sin autorización escrita.
- No citar la RTCR 20:2001 como vigente (derogada por S-07).
- No citar artículos o normas que no figuren verificados en `SOURCES.md`; si se necesitan, verificarlos primero en fuente oficial.

## 6. Afirmaciones prohibidas (hasta confirmación escrita de CTP/ARESEP)

"oficial", "certificado", "homologado", "aprobado por el CTP/ARESEP", "taxímetro legal/digital autorizado", "sustituye a la maría", "a prueba de fraude", "inviolable", "evidencia legal". Alternativas permitidas: "herramienta informativa de comparación", "prototipo", "no sustituye el taxímetro oficial autorizado", "las alertas son motivo de revisión, no prueba de fraude".

## 7. Pendientes humanos clave

- Verificar S-10 (CTP / La Gaceta) y registrar.
- Contratar revisión legal profesional.
- Enviar la consulta y custodiar el acuse y la respuesta.
- Asignar responsables e issues a cada brecha.
