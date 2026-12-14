# Política de retención y borrado — BORRADOR

**Versión:** 0.1 · **Estado:** borrador técnico. **Requiere revisión legal profesional.** Base normativa verificada en `docs/legal/SOURCES.md`: Ley 8968 (S-04): autodeterminación informativa (art. 4), consentimiento informado revocable (art. 5), retención máxima de 10 años salvo ley especial. Otras obligaciones de retención o borrado no están verificadas y se marcan REVISIÓN LEGAL.

## 1. Principios

1. Todos los datos son locales; el proyecto no tiene copias en servidores, por lo que la retención la controla el usuario en su dispositivo.
2. Minimización: la ubicación solo se captura durante un viaje activo.
3. Borrado explícito, comprensible y probado.
4. El borrado de datos no debe depender de red.
5. Sujeto a obligaciones legales de retención que apliquen al usuario (p. ej., un concesionario por su actividad): el proyecto no las ha verificado — REVISIÓN LEGAL.

## 2. Categorías y retención propuesta

Los plazos numéricos por defecto son **propuestas pendientes de decisión del dueño** (no hay base normativa verificada que fije un plazo menor al máximo de 10 años).

| Categoría | Contenido | Retención propuesta | Acción del usuario |
|---|---|---|---|
| Muestras GPS crudas de un viaje | Lat/lon/precisión/hora | [DECIDIR: p. ej. conservar con el viaje; evaluar reducir/resumir tras N días] | Borrar viaje |
| Resumen del viaje y recibo | Distancia, tiempo, tarifa aplicada, importe | Hasta que el usuario lo borre; recomendación de nunca exceder 10 años | Borrar viaje / historial |
| Eventos y cadena de integridad | Eventos, huellas SHA-256 | Mientras exista el viaje al que pertenecen | Se eliminan junto con el viaje |
| Perfil local de conductor | Datos opcionales | Hasta que el usuario lo borre | Editar/borrar perfil |
| Comparaciones manuales | Valores introducidos | Hasta que el usuario las borre | Borrar |
| Exportaciones | Archivos fuera de la app | Fuera del control de la app | Responsabilidad del usuario |
| Registros de diagnóstico locales | [si existen] | [DECIDIR: acotados y rotados] | Borrar |

## 3. Borrado

| Acción | Efecto | Estado de implementación |
|---|---|---|
| Borrar un viaje | Elimina muestras, eventos, recibo y su tramo de cadena | PENDIENTE — verificar |
| Borrar todo el historial | Elimina todos los viajes | PENDIENTE — verificar |
| Borrar perfil | Elimina el perfil local | PENDIENTE — verificar |
| Restablecer la app / "Borrar todos mis datos" | Elimina BD, claves del almacén seguro y preferencias | PENDIENTE — verificar |
| Desinstalar | Elimina el almacenamiento de la app (según el SO) | Comportamiento del sistema operativo |

Consideraciones técnicas a confirmar:
- Borrar un viaje de en medio de una cadena hash: definir si el historial conserva un marcador de borrado (la cadena detecta eliminación; el borrado voluntario por el usuario debe tener un evento explícito, no parecer manipulación). Decisión de diseño pendiente — ADR.
- SQLite puede dejar rastros en páginas libres: evaluar `VACUUM` tras borrados.
- Copias de seguridad del sistema operativo (Android/iOS) pueden contener datos: documentar y evaluar excluir la base de datos de las copias automáticas, según la política del dueño.
- Pruebas obligatorias: tras borrar, ningún dato reaparece; exportación y borrado cubiertos por tests (ver masterprompt, Fase 5).

## 4. Datos de pruebas de campo (Fase 7)

Los trazados reales de pruebas son datos personales de ubicación del equipo de pruebas: guardarlos fuera del repositorio, anonimizarlos (recortar inicio/fin cerca de domicilios) antes de compartir, definir su plazo de borrado [DECIDIR] y registrar el consentimiento de quienes viajen.

## 5. Atención de solicitudes

Al no haber servidor, no hay almacén central desde el cual atender solicitudes: el usuario ejerce el control en la app. [REVISIÓN LEGAL: si debe existir un canal de contacto y qué responder ante solicitudes sobre datos que el proyecto no posee.]

## 6. Pendientes humanos

- Decidir plazos por defecto (§2) y política de resumen de muestras crudas.
- Revisión legal.
- Implementar y probar los borrados (§3) y registrar el resultado de las pruebas.
