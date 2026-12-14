# Lista de verificación de publicación — Fase 9

**Versión:** 0.1 (BORRADOR) · **Estado general:** NO LISTO PARA PUBLICAR. Ningún ítem se marca "hecho" sin evidencia (comando ejecutado y resultado exacto, o documento enlazado).

Leyenda: [ ] pendiente · [x] hecho con evidencia · HUMANO = requiere acción del dueño · LEGAL = requiere revisión legal profesional.

Observación del repositorio al redactar: existen `app/lib`, `app/test`, `app/assets` y paquetes en `packages/`; **no existen** `app/android` ni `app/ios` (plataformas aún no generadas); no hay archivo `LICENSE` en la raíz.

## 1. Estado legal descrito con exactitud (criterio de salida)

- [ ] Etiqueta visible en app, tienda y notas: "prototipo / informativo / no sustituye el taxímetro oficial autorizado". (LEGAL)
- [ ] Ningún texto usa las afirmaciones prohibidas de `docs/legal/REGULATORY_GAP_PLAN.md` §6.
- [ ] Estado de S-10 (norma técnica CTP) verificado y registrado con fecha. (HUMANO)
- [ ] Consulta a CTP/ARESEP enviada y su respuesta registrada, o decisión documentada de publicar como herramienta informativa. (HUMANO + LEGAL)
- [ ] Paquetes tarifarios no validados etiquetados DEMO / NO OFICIAL; tarifas verificadas contra la resolución ARESEP vigente en la fecha de publicación (ver `TARIFF_UPDATE_POLICY.md`). (HUMANO)

## 2. Compilaciones y pruebas (criterio: compilaciones de lanzamiento con pruebas en verde)

Registrar el comando y el resultado exacto de cada ejecución.

- [ ] `flutter --version` registrado.
- [ ] `flutter pub get` en `app/` y en cada paquete de `packages/`.
- [ ] `dart format --output=none --set-exit-if-changed .`
- [ ] `flutter analyze` sin errores ni advertencias.
- [ ] `flutter test` en `app/` y en cada paquete.
- [ ] `flutter test integration_test` (permisos GPS y ciclo de vida del viaje) — requiere dispositivo/emulador.
- [ ] Generar plataformas (`app/android`, `app/ios`) y revisar manifiestos/plist (ver `PERMISSIONS_DECLARATION.md`). (HUMANO)
- [ ] `flutter build apk --release` / `flutter build appbundle --release` (requiere Android SDK; no instalado según `progreso.md`). (HUMANO)
- [ ] Compilación iOS de lanzamiento: requiere macOS/Xcode. Desde Windows **no se puede verificar**; no afirmar éxito. (HUMANO)
- [ ] Regresión de caídas, recuperación de viaje tras cierre forzado y batería (ver `docs/testing/FIELD_VALIDATION_PROTOCOL.md`). Resultados medidos: PENDIENTE — requiere dispositivo real.

## 3. Sin dependencia de red en el flujo de viaje

- [ ] Auditoría de red en CI: ninguna llamada HTTP/sockets en el flujo de viaje (búsqueda estática de `http`, `dart:io` sockets, `HttpClient`, URLs en código).
- [ ] Ningún SDK de analytics, telemetría, crash reporting remoto, push, mapas o geocodificación en `pubspec.yaml`/`pubspec.lock` (revisar dependencias transitivas).
- [ ] Manifiesto Android sin permiso `INTERNET` en el build de release (verificar; si el tooling de Flutter lo agrega solo en debug, confirmar que no está en release). 
- [ ] Prueba en modo avión: viaje completo sin errores; 0 solicitudes de red (medición: PENDIENTE — requiere dispositivo real).
- [ ] 0 solicitudes de ubicación sin viaje activo (PENDIENTE — requiere dispositivo real).

## 4. Sin secretos en el repositorio

- [ ] Búsqueda de secretos en el árbol y el historial (herramienta a elegir, p. ej. gitleaks o trufflehog; registrar versión y resultado). (HUMANO ejecuta)
- [ ] `.gitignore` excluye `*.jks`, `*.keystore`, `key.properties`, `*.p12`, `*.mobileprovision`, `.env*`, perfiles de aprovisionamiento.
- [ ] Ninguna clave de firma, contraseña ni token en archivos versionados ni en configuración de CI en claro.

## 5. Privacidad y consentimiento

- [ ] `PRIVACY_NOTICE_DRAFT.md` revisado por abogado y publicado en la app y la tienda. (LEGAL)
- [ ] Flujo de consentimiento/aviso en el primer uso implementado y probado (widget test).
- [ ] Exportación y borrado explícitos funcionando y probados.
- [ ] `RETENTION_AND_DELETION_POLICY.md` revisada. (LEGAL)
- [ ] Formularios de privacidad de tiendas (Google Play Data safety, App Store Privacy Nutrition Label) completados de forma coherente con la política; los requisitos vigentes se verifican en la documentación oficial de cada tienda en el momento. (HUMANO)

## 6. Permisos

- [ ] Solo ubicación mientras la app está en uso durante un viaje; ver `PERMISSIONS_DECLARATION.md`.
- [ ] Textos de justificación de permisos (iOS `NSLocationWhenInUseUsageDescription`, diálogos Android) revisados.
- [ ] Verificar que no se solicitan permisos innecesarios (contactos, almacenamiento amplio, cámara, micrófono, etc.).

## 7. Accesibilidad y términos

- [ ] Revisión de accesibilidad (contraste, tamaños de texto, lector de pantalla/semántica, estados de fallo claros). Resultado: PENDIENTE.
- [ ] Términos y limitaciones de uso redactados y revisados. (LEGAL)
- [ ] Estados de fallo claros para GPS apagado, permiso denegado, precisión baja.

## 8. Dependencias y licencias

Auditoría de licencias — **PENDIENTE**. Pasos:

1. Listar dependencias directas y transitivas: `flutter pub deps --style=list` en `app/` y en cada paquete (registrar salida).
2. Para cada paquete, leer la licencia en su repositorio/`pub.dev` y registrar: nombre, versión, licencia, compatibilidad con la distribución en tiendas. Dependencias directas actuales según `app/pubspec.yaml`: `sqflite`, `path`, `path_provider`, `crypto`, `flutter_secure_storage`, más paquetes locales.
3. Generar el listado de licencias de terceros que Flutter puede mostrar en la app (`LicenseRegistry`/pantalla de licencias) y verificar que se incluya.
4. Verificar `pub.dev`/avisos de seguridad (`flutter pub outdated`; advisories) y fijar versiones.
5. Verificar que ninguna licencia sea incompatible (copyleft fuerte) o desconocida; escalar a abogado si hay duda. (LEGAL)
6. Decidir y agregar el archivo `LICENSE` del propio proyecto. (HUMANO — el repositorio no lo tiene).
7. Si se activa el mapa offline opcional: licencia/atribución de los datos de mapa (no activado en MVP).

## 9. Firma de aplicaciones y canal de lanzamiento seguro — PENDIENTE

Android:
1. Generar clave de subida (upload key) y keystore de forma local; contraseñas en gestor de contraseñas, **nunca** en el repo.
2. Configurar `key.properties` local (ignorado por git) y `signingConfigs` de release.
3. Preferir Play App Signing (la clave de firma de la app la custodia la tienda según la documentación de Google Play vigente; verificar en la documentación oficial). Respaldo cifrado de la upload key fuera del repo.
4. Compilar `appbundle` firmado; verificar firma (`apksigner verify` / `jarsigner`) y registrar huella SHA-256 del certificado.
5. Canal: pruebas internas → cerradas → producción; sin distribución de APK sueltos por canales no controlados.

iOS (requiere macOS, Xcode y cuenta de Apple Developer — HUMANO):
1. Crear identificador de app, certificado de distribución y perfil de aprovisionamiento.
2. Archivar y subir mediante Xcode/herramienta oficial; distribuir por TestFlight antes de producción.
3. Guardar certificados `.p12` fuera del repo.

CI (si se usa): secretos en el almacén de secretos del proveedor; ejecuciones de release solo desde rama protegida; sin push a `main` sin autorización (AGENTS.md).

## 10. Revisión de cumplimiento de tiendas — PENDIENTE (HUMANO)

- [ ] Ficha de tienda: descripción acorde al estado "prototipo / informativo"; sin afirmaciones prohibidas.
- [ ] Políticas de la tienda sobre ubicación, apps de utilidad regulada y metadatos: leer la versión vigente en la documentación oficial de Google Play y App Store al momento del envío (no verificadas aquí).
- [ ] URL de política de privacidad pública. (HUMANO)
- [ ] Clasificación de contenido, país/región de distribución (Costa Rica) decididas.

## 11. Documentación

- [ ] `RELEASE_NOTES_DRAFT.md` actualizado con versión final y limitaciones.
- [ ] `CHANGELOG.md`, `SECURITY.md`, `CONTRIBUTING.md` (el masterprompt los prevé; verificar si existen).
- [ ] `docs/legal/` actualizada con el estado de S-10 y la respuesta de CTP/ARESEP.
- [ ] Informe de campo de Fase 7 (o declaración explícita de que no existe y limitaciones resultantes).

## 12. Decisión de publicación

Fecha: PENDIENTE · Responsable: PENDIENTE · Canal inicial sugerido: pruebas internas/cerradas (no producción abierta) mientras G-01…G-13 de `REGULATORY_GAP_PLAN.md` estén abiertas.
