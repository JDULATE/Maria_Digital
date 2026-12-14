# Política de actualización de tarifas — BORRADOR

**Versión:** 0.1 · **Estado:** borrador. Complementa ADR-0007 (actualización offline de tarifas) y `docs/legal/COSTA_RICA_REGULATORY_MATRIX.md` §5-§6. **Requiere confirmación de la ARESEP/CTP** sobre el procedimiento oficial permitido (brecha G-08) y revisión legal.

## 1. Principios

1. Importes, reglas y redondeo salen del **paquete tarifario**, no del código (AGENTS.md regla 7).
2. El paquete es versionado, con vigencia, autoridad, resolución de origen, checksum y `roundingPolicy`.
3. El viaje toma una **instantánea** del paquete al iniciar; una actualización posterior no altera viajes en curso ni pasados.
4. Sin descargas automáticas ni red: no hay actualización "en vivo" desde Internet en el flujo de viaje.
5. Ninguna tarifa es editable por el usuario.
6. Un paquete cuya validación legal no esté completa se etiqueta **DEMO / NO OFICIAL**.

## 2. Fuentes permitidas

Solo fuentes oficiales registradas en `SOURCES.md`: resoluciones tarifarias de la ARESEP (hoy RE-0139-IT-2026, S-11, vigente desde 27/10/2026), metodologías (S-12, S-13) y política de redondeo (S-14, S-15). La prensa no es fuente (hay una discrepancia de prensa de mayo/2026 documentada en la matriz).

## 3. Cadencia de vigilancia

La matriz indica que la ARESEP actualiza semestralmente; además existen ajustes extraordinarios. Un responsable [PENDIENTE: nombre] revisa el sitio oficial de la ARESEP: [frecuencia propuesta: al menos mensualmente y antes de cada lanzamiento — DECIDIR]. Resultado de cada revisión se registra (fecha, URL, resolución vigente).

## 4. Procedimiento de actualización

1. Detectar la nueva resolución vigente en fuente oficial; registrar en `SOURCES.md` (ID, fecha, URL).
2. Transcribir los valores (banderazo, variable ₡/km, demora ₡/h por base y tipo) a un nuevo paquete con versión superior, vigencia desde/hasta, resolución de origen y política de redondeo vigente. Los importes en enteros (colones), no `double`.
3. Revisión por segunda persona de cada valor contra la resolución (cuatro ojos); registrar quién y cuándo.
4. Calcular checksum del paquete y registrarlo.
5. Pruebas: valores de borde, redondeo con importes no múltiplos de ₡10, primer kilómetro, demora, y comparación con el paquete anterior. Todo en verde.
6. Publicar nueva versión de la app con el paquete (canal de distribución estándar) y notas de versión que indiquen la resolución y la fecha de vigencia.
7. Registrar el cambio en el changelog.

## 5. Vigencia y tarifas obsoletas

- Cada paquete tiene `vigente desde` y, si se conoce, `vigente hasta`.
- Si la fecha del dispositivo está fuera de la vigencia de todos los paquetes instalados, la app debe mostrar un aviso claro: "tarifa posiblemente desactualizada; verifique con la resolución vigente". No se bloquea el cálculo informativo, pero el recibo lo hace constar. [Implementación: PENDIENTE — verificar.]
- La fecha del dispositivo no es de confianza (puede ser alterada): se documenta como limitación.

## 6. Actualización por importación offline (opcional, ver ADR-0007)

Si se habilita importar un paquete firmado/verificado fuera de viaje: definir formato, verificación de checksum y firma, rechazo de paquetes con checksum inválido, y no aceptar paquetes durante un viaje. Mecanismo de firma de paquetes: PENDIENTE de decisión. Hasta que ARESEP/CTP confirmen un procedimiento oficial, la actualización se hace únicamente por nueva versión de la app.

## 7. Mapas (si aplica)

El MVP usa lienzo simple sin mapa base; no hay política de actualización de mapas. Si se activa el mapa offline opcional, definir antes: proveedor, licencia y atribución de datos, checksum y descarga solo fuera de viaje.

## 8. Pendientes humanos

- Nombrar responsable de vigilancia y frecuencia.
- Verificar con ARESEP/CTP el procedimiento oficial (consulta, pregunta 8).
- Antes de cada lanzamiento: contrastar los valores del paquete contra la resolución vigente a esa fecha.
