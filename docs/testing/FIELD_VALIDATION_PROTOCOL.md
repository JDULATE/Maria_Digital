# Protocolo de validación en campo — Fase 7

**Versión:** 0.1 (BORRADOR) · **Estado:** protocolo definido; **ninguna medición ejecutada** · **Complementa:** `PERFORMANCE_MEASUREMENT.md`, `DEVICE_MATRIX.md`, `TEST_STRATEGY.md`

Regla de honestidad: todo valor medido permanece como **PENDIENTE — requiere dispositivo real** hasta que exista un registro en el informe de campo (`FIELD_REPORT_TEMPLATE.md`). Este documento no contiene resultados. Los umbrales 3/5/10 % y el piso absoluto son **provisionales** (AGENTS.md regla 2; FASE_7).

## 1. Objetivo

Producir un informe de campo versionado que documente: envolvente de error de distancia, consumo (batería, CPU, RAM, almacenamiento) en Android e iOS, ausencia de defectos críticos de caída o pérdida de datos, y validación (o declaración explícita de provisionalidad) de los umbrales 3/5/10 % y el piso absoluto.

## 2. Limitaciones conocidas del entorno

- Mediciones iOS (Instruments) requieren macOS/Xcode; desde Windows no pueden ejecutarse. **Acción del dueño:** conseguir acceso a un Mac e iPhone reales. Hasta entonces, iOS = PENDIENTE.
- Android SDK aún no instalado en el entorno de desarrollo (según `progreso.md`). **Acción del dueño:** instalar Android SDK y dotar dispositivos físicos.
- Sin dispositivos reales no se cierra la Fase 0B ni la Fase 7.

## 3. Dispositivos

Seleccionar según `DEVICE_MATRIX.md` (marco): Android gama baja (2-3 GB RAM), gama media, Android reciente, iPhone antiguo soportado, iPhone reciente. Los modelos exactos se registran en el informe; hoy están **PENDIENTE — requiere dispositivo real**.

Montaje realista: soporte de parabrisas/tablero tal como lo usaría un taxista o pasajero; registrar la posición (tablero, parabrisas, bolsillo/regazo). Repetir al menos un recorrido con el teléfono en mano/regazo.

## 4. Referencia de distancia (verdad de terreno)

Definir antes de salir y registrar el método y su incertidumbre:

- Método A: tramo medido con cinta/rueda métrica calibrada (tramos cortos, cielo abierto).
- Método B: odómetro del vehículo, **calibrado** previamente contra el método A sobre un tramo conocido; registrar el factor de calibración.
- Método C: receptor GNSS de referencia de mayor categoría, si el dueño dispone de él.
- No se usa otra app de mapas como "verdad" sin documentar su incertidumbre.

Cada ruta debe tener una distancia de referencia con su incertidumbre estimada. Si no se puede estimar, se marca PENDIENTE y la ruta no sirve para validar umbrales.

## 5. Rutas repetibles

Cada ruta recibe un ID fijo, trazado documentado (inicio/fin, puntos de paso) y se recorre **al menos 3 veces** en condiciones distintas (hora/clima). Las rutas concretas (nombres de calles) las define el dueño; aquí solo se fija el tipo.

| ID | Escenario | Qué se busca | Duración sugerida | Trazado concreto |
|---|---|---|---|---|
| R1 | Cielo abierto | Línea base de mejor caso | 15-20 min | PENDIENTE — lo define el dueño |
| R2 | Calles urbanas densas | Efecto de cañón urbano, multitrayecto | 20-30 min | PENDIENTE |
| R3 | Pasos bajo nivel y túneles | Pérdida de señal, apagón GPS, recuperación | 10-20 min | PENDIENTE |
| R4 | Tráfico con paradas | Jitter en baja velocidad, demora, velocidad frontera | 30 min | PENDIENTE |
| R5 | Esperas largas (vehículo detenido) | Deriva estacionaria, distancia fantasma, consumo en espera | 30-60 min | PENDIENTE |
| R6 | Curvas y zonas de montaña | Submuestreo en curvas, sesgo de distancia | 30 min | PENDIENTE |
| R7 | Caminos rurales | Cobertura pobre, precisión baja | 30 min | PENDIENTE |
| R8 | Mala cobertura móvil | Confirmar que el viaje no depende de red | 20 min | PENDIENTE |
| R9 | Modo avión | Viaje completo sin red; 0 solicitudes de red | 20 min | PENDIENTE |
| R10 | Batería larga | Consumo/h estable, sin fugas de memoria | 60 min y varias horas | PENDIENTE |

## 6. Procedimiento por ejecución

1. Preparar dispositivos: batería 100 % (o nivel inicial registrado), brillo fijo, sin otras apps, versión de compilación y checksum registrados, almacenamiento libre registrado.
2. Dispositivos corriendo **a la vez** en el mismo vehículo, con inicio y fin **manuales** y sincronizados por señal verbal; registrar hora local de inicio/fin de cada uno.
3. Registrar condiciones: clima, obstrucciones (edificios, árboles, túneles), montaje, temperatura ambiente.
4. Iniciar viaje en cada dispositivo; no interactuar salvo lo planificado. Un viaje por dispositivo por ejecución.
5. Finalizar; exportar muestras, eventos y recibo desde cada dispositivo (formato de exportación vigente de la app).
6. Registrar: distancia calculada, distancia de referencia, diferencia absoluta y relativa, alertas generadas (tipo y cantidad), distancia faltante o sobrante, batería final, temperatura, observaciones (cortes, reinicios, caídas).
7. Repetir la ruta (mín. 3 veces) y variar frecuencia de muestreo según ADR de muestreo, documentando cada cambio con su evidencia.
8. Para R9: verificar 0 solicitudes de red (captura de tráfico o herramienta de plataforma; método a registrar).

## 7. Presupuestos a medir

Ningún presupuesto numérico se fija sin medición. Esta tabla define la métrica, el método y el criterio; el **valor objetivo** queda PENDIENTE hasta tener distribuciones medidas (excepto los cuatro absolutos, que son invariantes del diseño).

| Métrica | Método | Criterio / presupuesto | Estado |
|---|---|---|---|
| Solicitudes de ubicación sin viaje activo | Registro de la plataforma / profiler / logs de la app | **= 0** (invariante) | PENDIENTE — requiere dispositivo real |
| Solicitudes de red durante viaje offline | Modo avión + captura de tráfico/auditoría | **= 0** (invariante) | PENDIENTE — requiere dispositivo real |
| Crecimiento de memoria | Profiler en viaje de 1 h y varias horas | **Sin crecimiento no acotado** (invariante) | PENDIENTE — requiere dispositivo real |
| Animación continua / wakelocks innecesarios | Revisión de código + `dumpsys` / Instruments | **Ninguno** (invariante) | PENDIENTE — requiere dispositivo real |
| Almacenamiento por viaje (KB) | Tamaño de BD antes/después, por duración | Valor objetivo PENDIENTE | PENDIENTE — requiere dispositivo real |
| CPU promedio y pico | Android Studio Profiler / Instruments Time Profiler | Valor objetivo PENDIENTE | PENDIENTE — requiere dispositivo real |
| RAM promedio y pico | Profiler / Allocations | Valor objetivo PENDIENTE | PENDIENTE — requiere dispositivo real |
| Batería por hora (pantalla encendida / apagada) | Rutas de duración fija, batería inicial conocida | Valor objetivo PENDIENTE | PENDIENTE — requiere dispositivo real |
| Tamaño instalado (APK/IPA) | Artefacto de compilación de lanzamiento | Valor objetivo PENDIENTE | PENDIENTE — requiere dispositivo real |
| Tiempo de arranque en frío | Medición repetida (mín. 10 arranques), mediana y p95 | Valor objetivo PENDIENTE | PENDIENTE — requiere dispositivo real |
| Temperatura del dispositivo | Lectura de plataforma o termómetro IR | Registrar; sin objetivo | PENDIENTE — requiere dispositivo real |

## 8. Umbrales provisionales 3/5/10 % y piso absoluto

Estado actual: **provisionales**. Los porcentajes (3 %, 5 %, 10 %) y el piso absoluto de la comparación/alertas no han sido validados con datos. Su valor numérico del piso absoluto es PENDIENTE de definir con las distribuciones medidas.

Procedimiento de revisión:

1. Con todas las ejecuciones por escenario, calcular el error relativo `(calculada − referencia) / referencia` por dispositivo y ejecución.
2. Construir la distribución por escenario (mediana, p90, p95, máximo). Registrar tamaño de muestra.
3. Para tramos cortos, evaluar el error absoluto (m) porque el relativo es inestable; proponer el piso absoluto con base en esa distribución.
4. Evaluar, para cada umbral (3/5/10 %), la tasa de falsos positivos en rutas normales y la sensibilidad ante anomalías inyectadas/conocidas.
5. Decisión: **validar** (con evidencia citada en el informe) o **mantener explícitamente provisional** con las razones. No se ajustan umbrales para "que pasen".
6. Documentar en ADR cualquier cambio. Las alertas describen una anomalía a revisar; no son prueba de fraude (AGENTS.md regla 9).

## 9. Criterios de salida (FASE_7)

| Criterio | Estado |
|---|---|
| Informe de campo versionado | PENDIENTE — plantilla lista; sin datos |
| Envolvente de error documentada | PENDIENTE — requiere dispositivo real |
| Consumo medido en Android | PENDIENTE — requiere dispositivo real |
| Consumo medido en iOS | PENDIENTE — requiere dispositivo real y macOS/Xcode |
| Sin defectos críticos de caída o pérdida de datos | PENDIENTE — requiere dispositivo real |
| Umbrales 3/5/10 % y piso absoluto validados o marcados provisionales | Marcados provisionales (hoy) |

## 10. Acciones humanas

- Dueño: proveer dispositivos, vehículo, conductor, y definir trazados/ubicaciones concretas y método de referencia.
- Dueño: acceso a macOS/Xcode y iPhone para la parte iOS.
- Seguridad vial: el operador del teléfono no es el conductor; nadie manipula teléfonos mientras conduce.
- Privacidad: los trazados de prueba reales son datos personales de ubicación; tratar y almacenar según `docs/release/RETENTION_AND_DELETION_POLICY.md` y no publicarlos en el repositorio sin anonimizar.
