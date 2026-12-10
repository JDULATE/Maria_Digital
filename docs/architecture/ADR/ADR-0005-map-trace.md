# ADR-0005 — Trazo del recorrido y mapa offline opcional

**Estado:** Aceptado (Fase 0A)
**Fecha:** 9 de diciembre de 2026

## Contexto

El recorrido debe visualizarse sin mapa base (costo/licencias) y el mapa offline solo si su costo medido es aceptable.

## Decisión

- **MVP: lienzo simple** (CustomPainter) con posición actual y polyline de muestras aceptadas. Sin mapa base. Ligero, sin Internet, sin licencias de datos.
- El dibujo es solo visual y está separado del cálculo de distancia.
- Limitar redibujado (no animar continuamente); liberar objetos de dibujo antiguos cuando sea seguro; pausar seguimiento de cámara.
- Si hay muchos puntos, simplificar solo para dibujar, nunca para medir.
- **Mapa offline (opcional, Fase 4+):** solo si costo medido en tamaño/memoria/batería es aceptable. Paquetes regionales (provincia/zona metropolitana), nunca el país completo. Evaluar MapLibre Native + datos vectoriales (MBTiles/PMTiles u otro verificado), validar plugin/formato/licencia. Descarga/importación iniciada por el usuario con checksum y atribución, nunca durante un viaje. Sin teselas remotas durante un viaje. Atribución OSM y cumplimiento ODbL. Paquetes no forman parte del binario base.
- Si no hay paquete de mapa o la función no está habilitada: se muestra el lienzo simple, se conservan las coordenadas, no se bloquea iniciar/finalizar.

## Consecuencias

- El taxímetro funciona sin ningún mapa.
- El motor tarifario nunca depende de teselas, grafos viales, geocodificación ni enrutamiento.
- Presupuesto de memoria con viajes largos debe medirse (Fase 7).

## Alternativas consideradas

- Mapa con teselas remotas: no es offline; descartado para el núcleo.
- País completo offline: costo inaceptable; descartado.
