# Guía de prueba en Android real

**Requisitos (una sola vez)**
1. Instalar Android Studio (incluye Android SDK) y ejecutar `flutter config --android-sdk <ruta>`; luego `flutter doctor --android-licenses`.
2. En el teléfono: Opciones de desarrollador → Depuración USB. Conectar por USB y aceptar la huella.
3. `cd app && flutter devices` debe listar el teléfono; `flutter run`.

**Pruebas guiadas** (anotar resultados en `docs/testing/FIELD_REPORT_TEMPLATE.md`; no inventar valores)
1. Sin viaje: abrir la app y comprobar que NO aparece el icono de ubicación en la barra de estado (cero solicitudes sin viaje).
2. Permiso: tocar "Iniciar viaje"; denegar → debe mostrar mensaje y no iniciar. Repetir concediendo "mientras se usa".
3. GPS apagado: apagar ubicación del sistema → mensaje claro, sin viaje.
4. Viaje corto a pie/en auto (~1 km conocido): comparar distancia con un teléfono de referencia o con la ruta medida; registrar diferencia %.
5. Parada larga (≥2 min detenido): la calidad GPS debe seguir "buena" y no marcar vacío largo.
6. Modo avión durante el viaje: debe seguir midiendo (el núcleo no usa red).
7. Bloquear pantalla 2 min: debe aparecer la notificación "viaje en curso" y seguir acumulando.
8. Finalizar: el icono de ubicación debe desaparecer de inmediato; revisar Historial → recibo → integridad válida.
9. Comparación manual: introducir la distancia de otro teléfono y revisar el estado y el aviso de "no es prueba de fraude".
10. Ubicación simulada: activar una app de ubicación falsa en opciones de desarrollador; el viaje debe registrar el código `mocked_location` (señal, no acusación).

**Si algo falla:** `flutter logs` mientras se reproduce, y anotar modelo, versión de Android y pasos.
