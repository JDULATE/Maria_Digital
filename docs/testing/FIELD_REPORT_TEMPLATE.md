# Informe de campo — plantilla (Fase 7)

**Versión de la plantilla:** 0.1 · **Informe n.º:** PENDIENTE · **Versión de la app / commit:** PENDIENTE · **Fecha:** PENDIENTE

Instrucciones: copiar este archivo a `docs/testing/FIELD_REPORT_<AAAA-MM-DD>_vN.md`, llenar solo con datos realmente medidos. Cualquier celda sin medición real conserva el texto **PENDIENTE — requiere dispositivo real**. No estimar ni "completar por analogía". Ver `FIELD_VALIDATION_PROTOCOL.md`.

## 1. Resumen ejecutivo

PENDIENTE — requiere dispositivo real. (Redactar al final: qué se midió, qué no, defectos críticos, estado de umbrales.)

## 2. Dispositivos

| ID | Modelo | Categoría (matriz) | SO / versión | RAM | Batería (salud/capacidad) | Versión de app | Montaje |
|---|---|---|---|---|---|---|---|
| D1 | PENDIENTE — requiere dispositivo real | Android gama baja | | | | | |
| D2 | PENDIENTE — requiere dispositivo real | Android gama media | | | | | |
| D3 | PENDIENTE — requiere dispositivo real | Android reciente | | | | | |
| D4 | PENDIENTE — requiere dispositivo real | iPhone antiguo soportado | | | | | |
| D5 | PENDIENTE — requiere dispositivo real | iPhone reciente | | | | | |

## 3. Referencia de distancia

| Ruta | Método (A/B/C) | Factor de calibración | Distancia de referencia (m) | Incertidumbre (m) | Fecha de calibración |
|---|---|---|---|---|---|
| R1 | PENDIENTE — requiere dispositivo real | | | | |
| R2 | PENDIENTE — requiere dispositivo real | | | | |
| R3 | PENDIENTE — requiere dispositivo real | | | | |
| R4 | PENDIENTE — requiere dispositivo real | | | | |
| R5 | PENDIENTE — requiere dispositivo real | | | | |
| R6 | PENDIENTE — requiere dispositivo real | | | | |
| R7 | PENDIENTE — requiere dispositivo real | | | | |
| R8 | PENDIENTE — requiere dispositivo real | | | | |
| R9 | PENDIENTE — requiere dispositivo real | | | | |
| R10 | PENDIENTE — requiere dispositivo real | | | | |

## 4. Registro de ejecuciones

Una fila por dispositivo por ejecución.

| Ejecución | Ruta | Fecha/hora inicio–fin | Disp. | Clima | Obstrucciones | Precisión reportada (m, mediana/p95) | Dist. calculada (m) | Dist. referencia (m) | Dif. abs. (m) | Dif. rel. (%) | Faltante/sobrante | Alertas (tipo × cantidad) | Batería ini→fin (%) | Temp. (°C) | Incidentes |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| E01 | PENDIENTE | PENDIENTE | PENDIENTE | PENDIENTE | PENDIENTE | PENDIENTE | PENDIENTE | PENDIENTE | PENDIENTE | PENDIENTE | PENDIENTE | PENDIENTE | PENDIENTE | PENDIENTE | PENDIENTE |
| E02 | | | | | | | | | | | | | | | |
| E03 | | | | | | | | | | | | | | | |

(Agregar filas según se ejecute. Dejar vacío lo no ejecutado.)

## 5. Comparación entre teléfonos (misma ejecución)

| Ejecución | Ruta | Dist. máx. − mín. entre teléfonos (m) | Dispersión (%) | Dispositivo atípico | Observaciones |
|---|---|---|---|---|---|
| PENDIENTE — requiere dispositivo real | | | | | |

## 6. Envolvente de error por escenario

| Escenario | N ejecuciones | Error rel. mediana (%) | p90 (%) | p95 (%) | Máximo (%) | Error abs. mediana (m) | p95 (m) |
|---|---|---|---|---|---|---|---|
| Cielo abierto (R1) | PENDIENTE — requiere dispositivo real | | | | | | |
| Urbano denso (R2) | PENDIENTE — requiere dispositivo real | | | | | | |
| Túneles/pasos a desnivel (R3) | PENDIENTE — requiere dispositivo real | | | | | | |
| Tráfico con paradas (R4) | PENDIENTE — requiere dispositivo real | | | | | | |
| Esperas largas (R5) | PENDIENTE — requiere dispositivo real | | | | | | |
| Montaña/curvas (R6) | PENDIENTE — requiere dispositivo real | | | | | | |
| Rural (R7) | PENDIENTE — requiere dispositivo real | | | | | | |
| Mala cobertura móvil (R8) | PENDIENTE — requiere dispositivo real | | | | | | |
| Modo avión (R9) | PENDIENTE — requiere dispositivo real | | | | | | |

## 7. Presupuestos de recursos

### 7.1 Invariantes

| Métrica | Dispositivo | Método de verificación | Resultado | Cumple |
|---|---|---|---|---|
| Solicitudes de ubicación sin viaje = 0 | PENDIENTE — requiere dispositivo real | | | PENDIENTE |
| Solicitudes de red en viaje offline = 0 | PENDIENTE — requiere dispositivo real | | | PENDIENTE |
| Sin crecimiento no acotado de memoria | PENDIENTE — requiere dispositivo real | | | PENDIENTE |
| Sin animación continua / wakelocks innecesarios | PENDIENTE — requiere dispositivo real | | | PENDIENTE |

### 7.2 Consumo

| Métrica | D1 | D2 | D3 | D4 | D5 |
|---|---|---|---|---|---|
| Batería/h, pantalla encendida (%) | PENDIENTE — requiere dispositivo real | | | | |
| Batería/h, pantalla apagada (%) | PENDIENTE — requiere dispositivo real | | | | |
| Batería en prueba de varias horas (%) y duración | PENDIENTE — requiere dispositivo real | | | | |
| CPU promedio (%) | PENDIENTE — requiere dispositivo real | | | | |
| CPU pico (%) | PENDIENTE — requiere dispositivo real | | | | |
| RAM promedio (MB) | PENDIENTE — requiere dispositivo real | | | | |
| RAM pico (MB) | PENDIENTE — requiere dispositivo real | | | | |
| Almacenamiento por viaje (KB) y duración | PENDIENTE — requiere dispositivo real | | | | |
| Tamaño instalado (MB) | PENDIENTE — requiere dispositivo real | | | | |
| Arranque en frío (ms, mediana/p95) | PENDIENTE — requiere dispositivo real | | | | |
| Temperatura máxima (°C) | PENDIENTE — requiere dispositivo real | | | | |

Nota: D4/D5 (iOS) requieren macOS/Xcode (Instruments). Sin ello permanecen PENDIENTE.

## 8. Comportamiento en segundo plano y fiabilidad

| Prueba | Dispositivo | Resultado | Defecto (ID de issue) |
|---|---|---|---|
| Viaje con pantalla bloqueada | PENDIENTE — requiere dispositivo real | | |
| App en segundo plano ≥ 30 min | PENDIENTE — requiere dispositivo real | | |
| Cierre forzado y recuperación del viaje | PENDIENTE — requiere dispositivo real | | |
| Apagón de GPS prolongado (túnel) | PENDIENTE — requiere dispositivo real | | |
| Batería baja / ahorro de energía del SO | PENDIENTE — requiere dispositivo real | | |
| Pérdida o corrupción de datos | PENDIENTE — requiere dispositivo real | | |

## 9. Revisión de umbrales provisionales

| Umbral | Valor actual | Falsos positivos observados | Sensibilidad observada | Decisión (validado / provisional) | Evidencia |
|---|---|---|---|---|---|
| 3 % | provisional | PENDIENTE — requiere dispositivo real | PENDIENTE | PENDIENTE | |
| 5 % | provisional | PENDIENTE — requiere dispositivo real | PENDIENTE | PENDIENTE | |
| 10 % | provisional | PENDIENTE — requiere dispositivo real | PENDIENTE | PENDIENTE | |
| Piso absoluto (m) | PENDIENTE de definir | PENDIENTE — requiere dispositivo real | PENDIENTE | PENDIENTE | |

## 10. Ajustes de muestreo realizados

| Fecha | Cambio | Evidencia que lo motiva | ADR |
|---|---|---|---|
| PENDIENTE | | | |

## 11. Defectos y limitaciones

| ID issue | Severidad | Descripción | Estado |
|---|---|---|---|
| PENDIENTE | | | |

## 12. Veredicto de criterios de salida

| Criterio FASE_7 | Cumple | Evidencia |
|---|---|---|
| Informe versionado | PENDIENTE | |
| Envolvente de error documentada | PENDIENTE | |
| Consumo medido Android | PENDIENTE | |
| Consumo medido iOS | PENDIENTE | |
| Sin defectos críticos de caída/pérdida de datos | PENDIENTE | |
| Umbrales validados o explícitamente provisionales | PENDIENTE | |

## 13. Firmas y revisión

Ejecutado por: PENDIENTE · Revisado por: PENDIENTE · Fecha: PENDIENTE
Datos de ubicación crudos: no incluir en el repositorio sin anonimizar.
