# Modelo de amenazas y limitaciones — María Digital

Estado: borrador de Fase 6. Este documento describe lo que las medidas locales de María Digital **pueden y no pueden** hacer. No promete invulnerabilidad: ninguna medida local impide por completo la manipulación en un teléfono que la persona controla.

## 1. Alcance y principios

- App offline-first, sin backend, sin sincronización, sin terceros de confianza.
- Cada persona mide en su propio teléfono; la comparación es manual.
- Una anomalía o una discrepancia es **motivo de revisión, no prueba de fraude**. La UI describe y nunca acusa.
- Paquetes relacionados: `integrity` (cadena de eventos) y `comparison_engine` (comparación y códigos de anomalía).

## 2. Activos a proteger

1. Fidelidad de la distancia, el tiempo y la ruta registrados.
2. Tarifa fijada al iniciar el viaje y total calculado.
3. Detección de cambios posteriores a los eventos guardados.
4. Privacidad de la ubicación (los datos permanecen en el dispositivo).

## 3. Amenazas y limitaciones

### 3.1 GPS falso / ubicación simulada
- Amenaza: apps o herramientas que inyectan posiciones falsas.
- Mitigación parcial: se registra el indicador de ubicación simulada que reporta la plataforma por muestra (`MockLocationSignal`) y se resume en `AnomalyCode.ubicacionSimuladaReportada`; también se detectan saltos, velocidades implícitas imposibles, retrocesos de tiempo y vacíos largos.
- Limitación: es una señal de la plataforma, **no una prueba**. Puede dar falsos negativos (no aparece) y falsos positivos. Existen formas de falsificar GPS que no activan el indicador, incluido hardware o spoofing por radio.

### 3.2 Root / jailbreak
- Un dispositivo con root o jailbreak puede evadir o falsificar las verificaciones locales: ocultar el indicador de ubicación simulada, alterar la app, el almacenamiento o el reloj, y recalcular cadenas de hash.
- Las señales de integridad del dispositivo, si están disponibles, también pueden eludirse en ese entorno. Cuando no están disponibles se reporta `integridadDispositivoNoDisponible`, sin inferir culpa.

### 3.3 Cadena SHA-256 local
- La cadena por viaje detecta que un evento fue cambiado, eliminado o reordenado **si la cadena original se conserva o se verifica contra una copia previa**.
- **No es un sello de tiempo de terceros ni una firma.** Quien controla el dispositivo puede reconstruir una cadena completa y consistente desde cero. No demuestra cuándo ocurrió un viaje ni que los datos de origen eran reales.
- Un fallo de verificación se reporta como `integridadFallida`: motivo de revisión, no prueba de manipulación (también puede deberse a corrupción de datos).

### 3.4 Dos teléfonos no eliminan el GPS falso
- Comparar dos mediciones independientes reduce errores accidentales y hace más difícil una manipulación unilateral, pero **no la elimina**: ambos teléfonos pueden recibir señales falsas o coincidir en un error (multitrayecto, cañones urbanos, túneles).
- Coincidir no prueba que la ruta sea real; discrepar no prueba fraude. La diferencia puede venir del chipset, el SO, la posición del teléfono o la señal.

### 3.5 Umbrales provisionales
- Valores iniciales: `Dmin` = 1.000 m; viajes largos 0–3 % normal, >3–5 % observación, >5–10 % advertencia, >10 % discrepancia alta; viajes cortos por diferencia absoluta (≤50 m normal, >50 y ≤100 m observación, >100 m advertencia).
- **No son tolerancias legales ni intervalos de confianza calibrados.** Son configurables (`ComparisonThresholds`) y deben validarse con rutas controladas, varios teléfonos, versiones de SO y condiciones de señal (Fase 7).
- Calidad GPS insuficiente en cualquier medición produce `noConcluyente`, nunca un estado sospechoso.

### 3.6 Otras limitaciones
- Edición del reloj del dispositivo: los retrocesos de tiempo se señalan, pero un reloj adulterado de forma consistente no se detecta.
- Sin Internet no hay verificación externa de ningún dato.
- La app no recopila telemetría; por tanto no hay análisis centralizado de patrones.

## 4. Lo que el sistema no afirma

- No afirma que falsificar el GPS sea imposible.
- No afirma que un resultado normal garantice una medición correcta.
- No afirma que una discrepancia, anomalía o fallo de integridad indique intención de engañar.

## 5. Lenguaje de la UI

Todo texto de comparación incluye que una discrepancia no es prueba de fraude y que los umbrales son provisionales. Las descripciones de `AnomalyCode` son neutrales y se acompañan de `AnomalyCode.reviewNotice`.
