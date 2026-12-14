# Borrador de consulta escrita al CTP y a la ARESEP

**Estado:** BORRADOR — **NO ENVIADO**. Requiere (1) revisión legal profesional, (2) completar los campos [entre corchetes] por el dueño del proyecto, (3) envío por el canal oficial de cada entidad, con acuse de recibo.
Este borrador no contiene afirmaciones de certificación ni aprobación. Las normas citadas son únicamente las verificadas en `docs/legal/SOURCES.md`. Si la revisión legal considera que la consulta debe dirigirse además a otra entidad (p. ej., MOPT o una entidad de metrología), el dueño debe decidirlo; este borrador no lo asume.

---

**[Lugar], [fecha]**

Señores
Consejo de Transporte Público (CTP)
Autoridad Reguladora de los Servicios Públicos (ARESEP)

Asunto: Consulta sobre la posibilidad y la vía de aprobación o uso de una aplicación de medición por GPS de un tercero como taxímetro, y sobre los requisitos aplicables.

Estimados señores:

Yo, [nombre completo], [cédula/identificación], en calidad de [titular/representante] del proyecto "María Digital", con domicilio para notificaciones en [dirección] y correo [correo], me dirijo respetuosamente a ustedes para plantear la siguiente consulta.

## 1. Antecedentes

1. Desarrollamos "María Digital", una aplicación para teléfonos móviles (Android e iOS) que calcula distancia, tiempo y un importe de referencia mediante GPS, aplicando los valores y la metodología tarifaria publicados por la ARESEP (Resolución RE-0139-IT-2026 y metodologías vigentes de taxi). Funciona sin conexión a Internet, no envía datos a servidores y guarda la información únicamente en el dispositivo del usuario.
2. La aplicación se identifica actualmente como **prototipo / informativo**. **No se presenta como oficial, certificada, homologada ni como sustituto del taxímetro oficial autorizado**, y no se recomienda a ningún concesionario dejar de usar el equipo que la ley exige.
3. Hemos considerado: la Ley 7969 (Ley Reguladora del Servicio Público de Transporte Remunerado de Personas en Vehículos en la Modalidad de Taxi) y su reforma a los artículos 58 y 59 publicada en La Gaceta el 1 de junio de 2022; el Decreto Ejecutivo 45284-MOPT, Reglamento a la Ley 7969 (publicado el 12 de diciembre de 2025), incluyendo la remisión de sus artículos 5 inciso 9 y 57 a una norma técnica del CTP sobre mecanismos de control, supervisión y fiscalización; y la Ley 9078 (artículo 2, definición 116, y artículo 35 inciso g), que se refiere al taxímetro.
4. Según nuestra verificación a [fecha de la última verificación], [no hemos localizado la publicación de la norma técnica del CTP mencionada / la norma técnica fue publicada en (referencia y URL)]. [COMPLETAR tras verificar ctp.go.cr y La Gaceta.]

## 2. Consultas

Solicitamos respetuosamente respuesta escrita a lo siguiente:

1. ¿Se encuentra publicada y vigente la norma técnica del CTP a la que remiten los artículos 5 inciso 9 y 57 del Decreto 45284-MOPT? De no estarlo, ¿cuál es el estado del proceso y la fecha prevista?
2. ¿Puede una aplicación de medición por GPS desarrollada por un tercero ser aprobada, autorizada o utilizada como sistema de medición o taxímetro para efectos de la Ley 7969 y su reglamento? En caso afirmativo, ¿por cuál vía y ante cuál entidad (trámite, requisitos, plazos y costos)? En caso negativo, ¿qué fundamento normativo lo impide?
3. Considerando la reforma de 2022 al artículo 59 de la Ley 7969, ¿existe o se prevé una aplicación implementada por la ARESEP u otro mecanismo oficial, y pueden terceros participar?
4. ¿Qué requisitos de verificación metrológica aplican a un sistema de medición de taxi (entidad verificadora, ensayos, periodicidad)?
5. ¿Qué requisitos de control de software aplican (versionado, integridad, auditoría, actualizaciones)?
6. ¿Qué requisitos de pantalla o indicación al usuario aplican, y qué requisitos de precintado o sellado?
7. ¿Qué requisitos de auditoría, registro y custodia de datos del servicio aplican?
8. ¿Cuál es el procedimiento oficial para actualizar las tarifas y parámetros en un sistema de medición (incluida la política de redondeo vigente)?
9. ¿Puede una solución que utilice únicamente un teléfono inteligente (sin hardware dedicado) cumplir las mediciones exigidas? De no ser así, ¿qué elementos adicionales se exigirían?
10. ¿Existe objeción a que, mientras no exista vía de aprobación, la aplicación se distribuya como **herramienta informativa de comparación para el consumidor**, con la advertencia expresa de que no sustituye el taxímetro oficial autorizado y sin uso como medio de cobro? De haber condiciones o restricciones, solicitamos indicarlas.

## 3. Compromisos

Mientras no exista autorización expresa escrita: (a) no presentaremos la aplicación como oficial, certificada o aprobada; (b) no indicaremos a ningún concesionario que prescinda del taxímetro exigido por ley; (c) no la usaremos como medio oficial de cobro; (d) mantendremos la aplicación sin recolección remota de datos de ubicación.

## 4. Documentación disponible

Ponemos a disposición: descripción técnica, metodología de cálculo, pruebas y, cuando existan, resultados de validación en campo. [Anexar solo lo que exista; los resultados de campo hoy están PENDIENTES.]

## 5. Notificaciones

[Dirección, correo y teléfono.] Agradecemos su atención y quedamos atentos a su respuesta.

Atentamente,

[Firma] — [Nombre] — [Identificación]

---

## Notas internas (eliminar antes de enviar)

- Verificar el nombre oficial y el canal de recepción de cada entidad (correo oficial, plataforma, ventanilla) en sus sitios oficiales; no se verificó en este borrador.
- Revisión legal: confirmar si procede dirigir la consulta a ambas entidades en un solo escrito o en dos, si conviene invocar el derecho de petición (norma **no** verificada en `SOURCES.md`; no citada aquí) y plazos de respuesta.
- Al recibir respuesta o vencer el plazo: registrar issue/ADR y actualizar la matriz y `REGULATORY_GAP_PLAN.md`.
- La pregunta 10 es relevante para el criterio de salida de FASE_8 (herramienta informativa si no hay vía).
