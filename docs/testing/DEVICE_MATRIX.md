# Matriz de dispositivos de referencia

**Versión:** 1.1 · **Fecha:** 9 de diciembre de 2026

Dispositivos de referencia para pruebas de campo y rendimiento (Fase 7). Los presupuestos se fijan con mediciones reales.

## Categorías

| Categoría | Ejemplo | SO mínimo objetivo | Notas |
|---|---|---|---|
| Android gama baja | Dispositivo de entrada (2-3 GB RAM) | Android 8+ (API 26) o el mínimo soportado por Flutter estable | Peor caso de CPU/RAM/batería; prioridad alta |
| Android gama media | Gama media reciente | Android 10+ | Caso típico |
| Android reciente | Flagship | Android 13+ | Referencia de mejor caso |
| iPhone antiguo soportado | iPhone más antiguo soportado por la versión de iOS objetivo | iOS mínimo soportado por Flutter estable | Peor caso iOS; verificar políticas de App Store |
| iPhone reciente | iPhone reciente | iOS actual | Referencia de mejor caso |

## Dimensiones a medir por dispositivo

- Batería por hora de viaje activo (pantalla encendida/apagada).
- RAM pico y promedio.
- CPU promedio y pico.
- Almacenamiento por viaje (muestras + eventos + recibos).
- Tiempo de arranque en frío.
- Precisión de distancia vs. referencia en cielo abierto y zona urbana.
- Comportamiento en segundo plano (cortes, pérdida de señal).
- Temperatura del dispositivo.

## Escenarios de campo (Fase 7)

- Cielo abierto.
- Calles urbanas densas.
- Pasos bajo nivel y túneles.
- Tráfico con paradas.
- Esperas largas.
- Curvas y zonas de montaña.
- Caminos rurales.
- Mala cobertura móvil.
- Modo avión.

## Notas

- Varios teléfonos corriendo a la vez con inicio/fin manuales; comparar contra referencia y entre teléfonos.
- Repetir rutas; registrar modelo, SO, clima, obstrucciones, precisión, distancia, batería y temperatura.
- Probar modo avión.
- Pruebas de batería de 1 y varias horas.
- Perfilar CPU, RAM y crecimiento de almacenamiento.

## Supuestos

- Los dispositivos exactos se seleccionan en el spike 0B; esta matriz es el marco.
- No se fijan presupuestos numéricos hasta tener mediciones (regla 2).
