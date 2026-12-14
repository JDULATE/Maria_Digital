# Aviso de privacidad — BORRADOR

**Estado:** BORRADOR NO PUBLICADO. **Requiere revisión legal profesional** antes de publicarse (Ley 8968 y cualquier obligación adicional que no esté verificada en `docs/legal/SOURCES.md`, como inscripción de bases de datos, designación de responsable, contenido formal del aviso o plazos de respuesta: NO VERIFICADOS aquí).
Campos [entre corchetes] los completa el dueño.

---

# Aviso de privacidad de María Digital

**Versión:** [x.y] · **Vigente desde:** [fecha] · **Responsable del tratamiento:** [nombre/razón social, identificación, correo de contacto]

## 1. Qué es María Digital

Una aplicación **prototipo / informativa** que calcula distancia, tiempo y un importe de referencia de un trayecto usando el GPS del teléfono. **No es un taxímetro oficial, no está certificada ni aprobada por el CTP o la ARESEP y no sustituye el taxímetro oficial autorizado.**

## 2. Principio general: sus datos se quedan en su teléfono

- La aplicación funciona **sin Internet**. No tiene servidor, no tiene cuentas remotas, no usa analítica, telemetría, publicidad, notificaciones push ni servicios remotos de mapas o geocodificación.
- **No enviamos** su ubicación, sus viajes ni su perfil a nosotros ni a terceros.
- Cada persona mide en su propio teléfono. No hay emparejamiento, QR, Bluetooth ni sincronización con otros teléfonos.

## 3. Qué datos trata la aplicación

| Dato | Para qué | Dónde se guarda | Obligatorio |
|---|---|---|---|
| Ubicación GPS (latitud, longitud, precisión, hora) **solo durante un viaje activo** | Calcular distancia, tiempo, importe y dibujar el recorrido | Solo en el dispositivo (base local) | Sí, para medir un viaje |
| Datos del viaje (inicio, fin, distancia, tiempo, tarifa aplicada, importe, alertas, recibo) | Historial y recibo | Solo en el dispositivo | Sí |
| Registro de integridad (cadena de huellas SHA-256) | Detectar cambios posteriores en el registro | Solo en el dispositivo | Sí |
| Perfil de conductor local (opcional): [campos reales, p. ej. nombre/placa — CONFIRMAR con la implementación] | Personalizar recibos | Solo en el dispositivo | No; se puede usar como invitado |
| Datos de comparación introducidos manualmente | Comparar con otro importe | Solo en el dispositivo; no altera viajes propios | No |

No recolectamos identidad del pasajero. Los historiales de ubicación son datos personales; los tratamos con minimización.

## 4. Cuándo se usa la ubicación

Solo cuando usted inicia un viaje y mientras dura. Sin viaje activo la aplicación no solicita ubicación. Puede pedir el permiso de ubicación "mientras se usa la app"; ver `PERMISSIONS_DECLARATION.md`. [Si la implementación final exige un servicio en primer plano con notificación visible durante el viaje, indicarlo aquí.]

## 5. Base y consentimiento

La Ley 8968 reconoce la autodeterminación informativa (art. 4) y el consentimiento informado, previo y revocable (art. 5), según la verificación registrada en `SOURCES.md`. La aplicación le informa antes del primer viaje y le pide aceptar este aviso y conceder el permiso de ubicación. Puede revocar el permiso en los ajustes del sistema en cualquier momento (el efecto: no podrá medir viajes). [REVISIÓN LEGAL: forma y prueba del consentimiento.]

## 6. Conservación y borrado

Los datos se conservan en su teléfono hasta que usted los borre, según la política en `RETENTION_AND_DELETION_POLICY.md`. Puede borrar un viaje, el historial completo o todos los datos desde la aplicación; desinstalar la aplicación elimina los datos locales (comportamiento del sistema operativo; copias de seguridad del sistema operativo pueden existir según su configuración). [CONFIRMAR con la implementación.]

## 7. Exportación

Puede exportar sus viajes o recibos. El archivo exportado sale del control de la aplicación: quien lo reciba lo tratará como usted decida. [Describir formato y advertencia exacta cuando exista.]

## 8. Seguridad

Los datos están en almacenamiento local de la aplicación; claves, cuando existan, se guardan en el almacén seguro del sistema. La cadena SHA-256 local permite detectar cambios en el registro, **pero no es un sello de tiempo de un tercero ni garantiza que un registro sea infalsificable**. Una alerta de la aplicación es motivo de revisión, no prueba de fraude. [Estado del cifrado en reposo: ver ADR-0008; CONFIRMAR antes de afirmar.]

## 9. Sus derechos

Usted tiene derechos sobre sus datos personales conforme a la Ley 8968 [los derechos específicos, artículos y el procedimiento para ejercerlos: REVISIÓN LEGAL; no verificados en SOURCES.md]. Como los datos están solo en su teléfono, usted puede ver, exportar y borrar sus datos directamente en la aplicación. Contacto: [correo].

## 10. Menores de edad

[REVISIÓN LEGAL: edad mínima y tratamiento de menores.]

## 11. Cambios a este aviso

Publicaremos la nueva versión en la aplicación y en [URL]; el aviso indica su fecha de vigencia.

## 12. Limitaciones

La aplicación no sustituye el taxímetro oficial; el importe es de referencia. Ver términos y limitaciones [documento por redactar].

---

## Notas internas (eliminar antes de publicar)

- Verificar que cada fila de §3 corresponda exactamente a lo que la app guarda hoy.
- Los formularios de privacidad de las tiendas deben coincidir con este aviso.
- Si en el futuro se agrega cualquier red, analítica o reporte de fallas remoto, este aviso y la regla 1 de AGENTS.md deben revisarse primero.
