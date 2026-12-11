import 'package:gps_engine/gps_engine.dart';
import 'package:test/test.dart';

void main() {
  group('DistanceEngine - muestras válidas y distancia geodésica', () {
    test('calcula distancia conocida entre dos puntos (Haversine)', () {
      // San José, Costa Rica: ~9.9329, -84.0829
      // a ~2 km al norte (misma longitud, latitud + ~0.018° ≈ 2 km)
      final engine = DistanceEngine();
      final samples = [
        GpsSample(
          seq: 1,
          providerTimeMs: 1000,
          receivedMonotonicMs: 1000,
          latitude: 9.9329,
          longitude: -84.0829,
          accuracyMeters: 5.0,
        ),
        // ~2 km al norte, 200 segundos después (~36 km/h, velocidad razonable)
        GpsSample(
          seq: 2,
          providerTimeMs: 101000,
          receivedMonotonicMs: 101000,
          latitude: 9.9509, // ~2 km al norte
          longitude: -84.0829,
          accuracyMeters: 5.0,
        ),
      ];

      final result = engine.process(samples);

      expect(result.totalMeters, greaterThan(1800));
      expect(result.totalMeters, lessThan(2200));
      expect(result.acceptedCount, equals(2));
      expect(result.rejectedCount, equals(0));
      expect(result.gpsQuality, equals('buena'));
    });

    test('primera muestra se acepta aunque no haya previa', () {
      final engine = DistanceEngine();
      final samples = [
        GpsSample(
          seq: 1,
          providerTimeMs: 1000,
          receivedMonotonicMs: 1000,
          latitude: 9.9329,
          longitude: -84.0829,
          accuracyMeters: 5.0,
        ),
      ];

      final result = engine.process(samples);

      expect(result.totalMeters, equals(0.0));
      expect(result.acceptedCount, equals(1));
    });
  });

  group('DistanceEngine - filtros de validación', () {
    test('rechaza coordenadas fuera de rango', () {
      final engine = DistanceEngine();
      final samples = [
        GpsSample(
          seq: 1,
          providerTimeMs: 1000,
          receivedMonotonicMs: 1000,
          latitude: 91.0, // inválida (>90)
          longitude: -84.0829,
          accuracyMeters: 5.0,
        ),
        GpsSample(
          seq: 2,
          providerTimeMs: 2000,
          receivedMonotonicMs: 2000,
          latitude: 9.9329,
          longitude: -84.0829,
          accuracyMeters: 5.0,
        ),
      ];

      final result = engine.process(samples);

      expect(result.rejectedCount, greaterThan(0));
      expect(result.reasonCodes, contains('invalid_latitude'));
    });

    test('rechaza muestras con baja precisión', () {
      final engine = DistanceEngine();
      final samples = [
        GpsSample(
          seq: 1,
          providerTimeMs: 1000,
          receivedMonotonicMs: 1000,
          latitude: 9.9329,
          longitude: -84.0829,
          accuracyMeters: 5.0,
        ),
        GpsSample(
          seq: 2,
          providerTimeMs: 2000,
          receivedMonotonicMs: 2000,
          latitude: 9.9330,
          longitude: -84.0829,
          accuracyMeters: 100.0, // peor que 50m umbral
        ),
      ];

      final result = engine.process(samples);

      expect(result.rejectedCount, equals(1));
      expect(result.reasonCodes, contains('low_accuracy'));
    });

    test('rechaza salto físicamente imposible (velocidad > 180 km/h)', () {
      final engine = DistanceEngine();
      // Dos puntos a 100 km de distancia en 1 segundo = imposible
      final samples = [
        GpsSample(
          seq: 1,
          providerTimeMs: 1000,
          receivedMonotonicMs: 1000,
          latitude: 9.9329,
          longitude: -84.0829,
          accuracyMeters: 5.0,
        ),
        GpsSample(
          seq: 2,
          providerTimeMs: 2000, // 1 segundo después
          receivedMonotonicMs: 2000,
          latitude: 10.0, // ~75 km al norte
          longitude: -84.0829,
          accuracyMeters: 5.0,
        ),
      ];

      final result = engine.process(samples);

      expect(result.rejectedCount, greaterThan(0));
      expect(result.reasonCodes, contains('impossible_jump'));
    });

    test('rechaza muestra duplicada (mismas coordenadas y tiempo)', () {
      final engine = DistanceEngine();
      const lat = 9.9329;
      const lon = -84.0829;
      final samples = [
        GpsSample(
          seq: 1,
          providerTimeMs: 1000,
          receivedMonotonicMs: 1000,
          latitude: lat,
          longitude: lon,
          accuracyMeters: 5.0,
        ),
        GpsSample(
          seq: 2,
          providerTimeMs: 1000, // mismo tiempo = duplicado/fuera de orden
          receivedMonotonicMs: 1000,
          latitude: lat,
          longitude: lon,
          accuracyMeters: 5.0,
        ),
      ];

      final result = engine.process(samples);

      expect(result.rejectedCount, greaterThan(0));
    });

    test('rechaza muestras fuera de orden (tiempo decreciente)', () {
      final engine = DistanceEngine();
      final samples = [
        GpsSample(
          seq: 1,
          providerTimeMs: 2000,
          receivedMonotonicMs: 2000,
          latitude: 9.9329,
          longitude: -84.0829,
          accuracyMeters: 5.0,
        ),
        GpsSample(
          seq: 2,
          providerTimeMs: 1000, // tiempo anterior = fuera de orden
          receivedMonotonicMs: 1000,
          latitude: 9.9330,
          longitude: -84.0829,
          accuracyMeters: 5.0,
        ),
      ];

      final result = engine.process(samples);

      expect(result.rejectedCount, greaterThan(0));
    });
  });

  group('DistanceEngine - supresión de jitter con vehículo detenido', () {
    test('suprime segmento menor al umbral cuando vehículo está detenido', () {
      final engine = DistanceEngine();
      const lat = 9.9329;
      const lon = -84.0829;
      final samples = [
        // Primera muestra: establece posición
        GpsSample(
          seq: 1,
          providerTimeMs: 1000,
          receivedMonotonicMs: 1000,
          latitude: lat,
          longitude: lon,
          accuracyMeters: 5.0,
        ),
        // Segunda muestra: muy cerca (1 metro), vehículo se marca como detenido
        GpsSample(
          seq: 2,
          providerTimeMs: 101000, // ~1.6 min después, 1 metro de distancia
          receivedMonotonicMs: 101000,
          latitude: lat,
          longitude: lon + 0.00001, // ~1 metro al este
          accuracyMeters: 5.0,
        ),
        // Tercera muestra: muy cerca de la segunda y vehículo ya detenido → jitter suprimido
        GpsSample(
          seq: 3,
          providerTimeMs: 102000,
          receivedMonotonicMs: 102000,
          latitude: lat,
          longitude: lon + 0.000015, // ~0.5 metro más
          accuracyMeters: 5.0,
        ),
      ];

      final result = engine.process(samples);

      // El tercer segmento debe suprimirse como jitter de vehículo detenido
      expect(result.reasonCodes, contains('stopped_jitter'));
    });
  });

  group('DistanceEngine - calidad GPS', () {
    test('retorna no_disponible cuando no hay muestras', () {
      final engine = DistanceEngine();
      final result = engine.process(<GpsSample>[]);

      expect(result.gpsQuality, equals('no_disponible'));
      expect(result.totalMeters, equals(0.0));
    });

    test('retorna degradada cuando muchas muestras son rechazadas', () {
      final engine = DistanceEngine();
      final samples = List.generate(10, (i) {
        return GpsSample(
          seq: i + 1,
          providerTimeMs: 1000 + i * 1000,
          receivedMonotonicMs: 1000 + i * 1000,
          latitude: 9.9329,
          longitude: -84.0829,
          accuracyMeters: i < 2 ? 5.0 : 100.0, // 8 de 10 con baja precisión
        );
      });

      final result = engine.process(samples);

      expect(result.rejectedCount, greaterThan(0));
      // La calidad debería ser degradada o no_disponible por muchas rechazas
      expect(['degradada', 'no_disponible'], contains(result.gpsQuality));
    });
  });

  group('DistanceEngine - determinismo', () {
    test('mismas muestras producen mismo resultado', () {
      final engine = DistanceEngine();
      final samples = [
        GpsSample(
          seq: 1,
          providerTimeMs: 1000,
          receivedMonotonicMs: 1000,
          latitude: 9.9329,
          longitude: -84.0829,
          accuracyMeters: 5.0,
        ),
        GpsSample(
          seq: 2,
          providerTimeMs: 2000,
          receivedMonotonicMs: 2000,
          latitude: 9.9330,
          longitude: -84.0829,
          accuracyMeters: 5.0,
        ),
        GpsSample(
          seq: 3,
          providerTimeMs: 3000,
          receivedMonotonicMs: 3000,
          latitude: 9.9331,
          longitude: -84.0829,
          accuracyMeters: 5.0,
        ),
      ];

      final r1 = engine.process(samples);
      final r2 = engine.process(List<GpsSample>.from(samples));

      expect(r1.totalMeters, equals(r2.totalMeters));
      expect(r1.acceptedCount, equals(r2.acceptedCount));
      expect(r1.rejectedCount, equals(r2.rejectedCount));
    });
  });
}
