import 'package:trace_engine/trace_engine.dart';
import 'package:test/test.dart';

void main() {
  group('PolylineSimplifier', () {
    test('devuelve los mismos puntos si hay 2 o menos', () {
      final points = [
        TracePoint(latitude: 9.9329, longitude: -84.0829, providerTimeMs: 1000),
        TracePoint(latitude: 9.9330, longitude: -84.0829, providerTimeMs: 2000),
      ];

      final result = PolylineSimplifier.simplify(points);

      expect(result, equals(points));
      expect(result.length, equals(2));
    });

    test('devuelve lista vacía si no hay puntos', () {
      final result = PolylineSimplifier.simplify(<TracePoint>[]);
      expect(result, isEmpty);
    });

    test('elimina puntos intermedios colineales dentro del umbral', () {
      final points = [
        TracePoint(latitude: 9.9329, longitude: -84.0829, providerTimeMs: 1000),
        TracePoint(
            latitude: 9.9329,
            longitude: -84.08291,
            providerTimeMs: 1100), // ~1 m
        TracePoint(
            latitude: 9.9329,
            longitude: -84.08292,
            providerTimeMs: 1200), // ~2 m
        TracePoint(
            latitude: 9.9330,
            longitude: -84.0829,
            providerTimeMs: 1300), // ~1.1 km al norte
      ];

      final result = PolylineSimplifier.simplify(
        points,
        toleranceMeters: 10.0,
      );

      // Los puntos intermedios muy cercanos deben eliminarse, quedando
      // el primero, el último y posiblemente uno intermedio.
      expect(result.length, lessThan(points.length));
      expect(result.first, equals(points.first));
      expect(result.last, equals(points.last));
    });

    test('con tolerancia 0 no elimina puntos', () {
      final points = [
        TracePoint(latitude: 9.9329, longitude: -84.0829, providerTimeMs: 1000),
        TracePoint(latitude: 9.9330, longitude: -84.0828, providerTimeMs: 2000),
        TracePoint(latitude: 9.9331, longitude: -84.0829, providerTimeMs: 3000),
      ];

      final result = PolylineSimplifier.simplify(
        points,
        toleranceMeters: 0.0,
      );

      expect(result.length, equals(points.length));
    });

    test('mantiene el orden temporal de los puntos', () {
      final points = List.generate(10, (i) {
        return TracePoint(
          latitude: 9.9329 + i * 0.0001,
          longitude: -84.0829,
          providerTimeMs: 1000 + i * 1000,
        );
      });

      final result = PolylineSimplifier.simplify(points, toleranceMeters: 50.0);

      for (var i = 0; i < result.length - 1; i++) {
        expect(
            result[i].providerTimeMs, lessThan(result[i + 1].providerTimeMs));
      }
    });
  });

  group('Viewport', () {
    test('crea viewport desde puntos vacíos', () {
      final viewport = Viewport.fromPoints(
        <TracePoint>[],
        width: 300,
        height: 200,
      );

      expect(viewport.width, equals(300));
      expect(viewport.height, equals(200));
      expect(viewport.hasPoints, isFalse);
    });

    test('transforma punto a coordenadas de pantalla', () {
      final points = [
        TracePoint(latitude: 9.9329, longitude: -84.0829, providerTimeMs: 1000),
        TracePoint(latitude: 9.9331, longitude: -84.0827, providerTimeMs: 2000),
      ];

      final viewport = Viewport.fromPoints(
        points,
        width: 300,
        height: 200,
        margin: 20,
      );

      final sp = viewport.toScreenPoint(points.first);

      expect(sp.x, greaterThanOrEqualTo(20));
      expect(sp.x, lessThanOrEqualTo(280));
      expect(sp.y, greaterThanOrEqualTo(20));
      expect(sp.y, lessThanOrEqualTo(180));
    });

    test('todos los puntos caben dentro del lienzo con margen', () {
      final points = List.generate(20, (i) {
        return TracePoint(
          latitude: 9.9329 + i * 0.0005,
          longitude: -84.0829 + i * 0.0005,
          providerTimeMs: 1000 + i * 1000,
        );
      });

      final viewport = Viewport.fromPoints(
        points,
        width: 400,
        height: 300,
        margin: 30,
      );

      for (final p in points) {
        final sp = viewport.toScreenPoint(p);
        expect(sp.x, greaterThanOrEqualTo(30));
        expect(sp.x, lessThanOrEqualTo(370));
        expect(sp.y, greaterThanOrEqualTo(30));
        expect(sp.y, lessThanOrEqualTo(270));
      }
    });

    test('puntos idénticos crean viewport válido', () {
      final points = [
        TracePoint(latitude: 9.9329, longitude: -84.0829, providerTimeMs: 1000),
        TracePoint(latitude: 9.9329, longitude: -84.0829, providerTimeMs: 2000),
      ];

      final viewport = Viewport.fromPoints(
        points,
        width: 200,
        height: 200,
      );

      expect(viewport.hasPoints, isFalse);
      // No debe lanzar excepción al transformar.
      final sp = viewport.toScreenPoint(points.first);
      expect(sp.x.isFinite, isTrue);
      expect(sp.y.isFinite, isTrue);
    });
  });
}
