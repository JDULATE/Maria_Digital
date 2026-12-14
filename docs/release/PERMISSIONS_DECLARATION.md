# Declaración de permisos Android / iOS — BORRADOR

**Versión:** 0.1 · **Estado:** diseño objetivo. El repositorio **aún no contiene** `app/android` ni `app/ios` (plataformas sin generar) ni el plugin de ubicación en `app/pubspec.yaml`; esta declaración no refleja manifiestos reales. Al generarlos, verificar cada línea contra los archivos reales y la documentación oficial de plataforma vigente (las reglas de `SOURCES.md` son del 10/12/2026).

## Principios

- Un solo permiso sensible: **ubicación**, solicitada y usada **solo durante un viaje activo**, con la app en uso.
- Sin ubicación "siempre" (background location permanente), sin ubicación fuera de un viaje.
- Sin red: no se declara acceso a Internet en el build de release (verificar en el manifiesto fusionado).
- Sin perfiles de permisos conductor/pasajero: una sola app.
- Sin contactos, cámara, micrófono, almacenamiento amplio, Bluetooth, notificaciones push ni identificadores publicitarios.

## Android

Base verificada en `SOURCES.md` (developer.android.com, 10/12/2026): servicio en primer plano con `android:foregroundServiceType="location"`, permiso `FOREGROUND_SERVICE_LOCATION`, `ACCESS_FINE_LOCATION`/`ACCESS_COARSE_LOCATION`; Android 12+ restringe iniciar servicios en primer plano desde segundo plano; Android 14+ obliga a declarar el tipo de servicio.

| Permiso | Se declara | Motivo | Cuándo se solicita |
|---|---|---|---|
| `ACCESS_FINE_LOCATION` | Sí | Distancia precisa del viaje | Al iniciar el primer viaje, con explicación previa |
| `ACCESS_COARSE_LOCATION` | Sí (requerido junto al fino en la solicitud en tiempo de ejecución, según documentación vigente — verificar) | Opción de ubicación aproximada que el usuario puede elegir | Junto con el anterior |
| `FOREGROUND_SERVICE` y `FOREGROUND_SERVICE_LOCATION` | Solo si se confirma que el viaje debe continuar con la pantalla bloqueada o la app minimizada (decisión de ADR de GPS/muestreo; depende del spike 0B) | Mantener la medición durante el viaje con notificación visible | Se activa al iniciar un viaje; se detiene al finalizar |
| `POST_NOTIFICATIONS` | Solo si el servicio en primer plano requiere notificación visible en Android 13+; verificar en documentación vigente | Mostrar que hay un viaje activo | Con el primer viaje |
| `ACCESS_BACKGROUND_LOCATION` | **No** | No se necesita: la medición ocurre con un servicio en primer plano, no en segundo plano libre | — |
| `INTERNET` | **No** en release | Sin red | — |
| `WAKE_LOCK` | Solo si el plugin lo exige y se justifica con medición | Evitar wakelocks innecesarios (presupuesto Fase 7) | — |

Pendiente: revisar el manifiesto fusionado (`app/build/.../AndroidManifest.xml`) para detectar permisos que agreguen plugins; eliminar con `tools:node="remove"` los innecesarios. Preparar la declaración de ubicación/servicios en primer plano que Google Play exija en su consola (formulario y requisitos actuales: verificar en la documentación oficial; HUMANO).

## iOS

Base verificada en `SOURCES.md`: `UIBackgroundModes` con `location`, `allowsBackgroundLocationUpdates = true`, `showsBackgroundLocationIndicator`; tras cierre forzado iOS no relanza la app con solo "When In Use".

| Clave / capacidad | Se declara | Valor / motivo |
|---|---|---|
| `NSLocationWhenInUseUsageDescription` | Sí | Texto propuesto: "María Digital usa su ubicación solo durante un viaje para calcular la distancia, el tiempo y el importe de referencia. Los datos se quedan en su teléfono." (revisar redacción) |
| `NSLocationAlwaysAndWhenInUseUsageDescription` / "Always" | **No** | No se solicita permiso permanente |
| `UIBackgroundModes: location` | Solo si el spike 0B confirma que el viaje debe continuar con la pantalla bloqueada; con permiso "When In Use" y el indicador de ubicación en segundo plano visible | Continuidad del viaje activo |
| `NSLocationTemporaryUsageDescriptionDictionary` | No previsto | — |
| Seguimiento (ATT), `NSUserTrackingUsageDescription` | **No** | No hay seguimiento |
| App Transport Security | Sin excepciones | Sin red |
| Privacy manifest (`PrivacyInfo.xcprivacy`) | Preparar | Declarar tipos de datos y APIs "required reason" que usen la app y sus paquetes; requisito de Apple a verificar en documentación oficial vigente (HUMANO, requiere macOS/Xcode) |

Todo lo de iOS requiere macOS/Xcode y dispositivo real para verificarse; desde Windows permanece PENDIENTE.

## Flujo de solicitud (ambas plataformas)

1. Pantalla previa propia (sin pedir permiso aún) que explica: qué se usa, cuándo, que los datos quedan locales.
2. Solicitud del permiso del sistema solo al iniciar el primer viaje.
3. Si se deniega: estado claro, sin bucles de solicitud; indicar cómo habilitarlo en ajustes.
4. Si se otorga ubicación aproximada: advertir que la medición puede ser imprecisa y marcarlo en el recibo/alertas.
5. Al finalizar el viaje: se detienen las actualizaciones de ubicación y el servicio en primer plano (verificado con 0 solicitudes de ubicación sin viaje: PENDIENTE — requiere dispositivo real).

## Coherencia con otras declaraciones

Este documento, `PRIVACY_NOTICE_DRAFT.md` y los formularios de privacidad de las tiendas deben decir lo mismo. Cualquier cambio de permisos exige actualizar los tres.
