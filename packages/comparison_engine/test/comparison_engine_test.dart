import 'package:comparison_engine/comparison_engine.dart';
import 'package:test/test.dart';

ComparisonResult c(double a, double b,
        [GpsQuality q1 = GpsQuality.buena, GpsQuality q2 = GpsQuality.buena]) =>
    const ComparisonEngine().compare(
        distance1Meters: a, distance2Meters: b, quality1: q1, quality2: q2);

void main() {
  group('largos (porcentaje)', () {
    test('iguales es normal', () {
      expect(c(5000, 5000).status, ComparisonStatus.normal);
      expect(c(5000, 5000).percentDifference, 0);
    });
    test('límites exactos 3/5/10 %', () {
      expect(c(1000, 970).status, ComparisonStatus.normal); // 3 % exacto
      expect(c(1000, 969).status, ComparisonStatus.observacion);
      expect(c(1000, 950).status, ComparisonStatus.observacion); // 5 %
      expect(c(1000, 949).status, ComparisonStatus.advertencia);
      expect(c(1000, 900).status, ComparisonStatus.advertencia); // 10 %
      expect(c(1000, 899).status, ComparisonStatus.discrepanciaAlta);
    });
    test('límites exactos con distancias grandes', () {
      expect(c(10000, 9700).status, ComparisonStatus.normal);
      expect(c(10000, 9500).status, ComparisonStatus.observacion);
      expect(c(10000, 9000).status, ComparisonStatus.advertencia);
      expect(c(10000, 8999).status, ComparisonStatus.discrepanciaAlta);
    });
    test('simétrico', () {
      expect(c(900, 1000).status, c(1000, 900).status);
      expect(c(900, 1000).percentDifference, c(1000, 900).percentDifference);
    });
    test('porcentaje y diferencia absoluta', () {
      final r = c(2000, 1800);
      expect(r.absoluteDifferenceMeters, 200);
      expect(r.percentDifference, closeTo(10, 1e-9));
      expect(r.shortTrip, isFalse);
    });
    test('una en cero con la otra larga es discrepancia alta', () {
      final r = c(0, 5000);
      expect(r.percentDifference, 100);
      expect(r.status, ComparisonStatus.discrepanciaAlta);
    });
  });

  group('cortos (absoluto)', () {
    test('límites 50 y 100 m', () {
      expect(c(500, 450).status, ComparisonStatus.normal);
      expect(c(500, 449).status, ComparisonStatus.observacion);
      expect(c(500, 400).status, ComparisonStatus.observacion);
      expect(c(500, 399).status, ComparisonStatus.advertencia);
      expect(c(500, 399).shortTrip, isTrue);
    });
    test('porcentaje alto en viaje corto no escala a discrepancia alta', () {
      expect(c(0, 40).status, ComparisonStatus.normal);
      expect(c(0, 40).percentDifference, 100);
      expect(c(0, 150).status, ComparisonStatus.advertencia);
    });
    test('Dmin exacto es largo; justo debajo es corto', () {
      expect(c(1000, 900).shortTrip, isFalse);
      expect(c(1000, 900).status, ComparisonStatus.advertencia);
      expect(c(999.9, 899.9).shortTrip, isTrue);
      expect(c(999.9, 899.9).status, ComparisonStatus.observacion);
      // 1000 vs 950: largo, 5 % -> observación; no corto
      expect(c(1000, 950).status, ComparisonStatus.observacion);
    });
  });

  group('cero', () {
    test('ambas 0: porcentaje no aplica y es normal', () {
      final r = c(0, 0);
      expect(r.percentDifference, isNull);
      expect(r.absoluteDifferenceMeters, 0);
      expect(r.status, ComparisonStatus.normal);
    });
    test('ambas 0 con calidad insuficiente es no concluyente', () {
      expect(c(0, 0, GpsQuality.insuficiente).status,
          ComparisonStatus.noConcluyente);
    });
  });

  group('calidad', () {
    test('insuficiente en cualquiera es no concluyente', () {
      for (final big in [5000.0, 100.0]) {
        expect(c(big, big * 0.5, GpsQuality.insuficiente).status,
            ComparisonStatus.noConcluyente);
        expect(
            c(big, big * 0.5, GpsQuality.buena, GpsQuality.insuficiente).status,
            ComparisonStatus.noConcluyente);
        expect(
            c(big, big, GpsQuality.insuficiente, GpsQuality.insuficiente)
                .status,
            ComparisonStatus.noConcluyente);
      }
    });
    test('degradada sí clasifica', () {
      expect(
          c(5000, 5000, GpsQuality.degradada).status, ComparisonStatus.normal);
    });
  });

  group('entradas inválidas', () {
    test('negativas, NaN, infinito', () {
      for (final bad in [-1.0, double.nan, double.infinity, -0.1]) {
        expect(() => c(bad, 10), throwsArgumentError);
        expect(() => c(10, bad), throwsArgumentError);
      }
    });
  });

  group('texto', () {
    test('siempre aclara que no es prueba de fraude y nunca acusa', () {
      final cases = [
        c(0, 0),
        c(5000, 5000),
        c(5000, 4900),
        c(5000, 4600),
        c(5000, 1000),
        c(100, 300),
        c(5000, 1, GpsQuality.insuficiente),
      ];
      for (final r in cases) {
        expect(r.message, contains('no es prueba de fraude'));
        expect(r.message, contains('provisionales'));
        final lower = r.message.toLowerCase();
        expect(lower, isNot(contains('fraudulent')));
        expect(lower, isNot(contains('estafa')));
        expect(lower, isNot(contains('trampa')));
        expect(lower, isNot(contains('manipul')));
      }
    });
    test('no concluyente lo dice', () {
      expect(c(10, 20, GpsQuality.insuficiente).message,
          contains('no concluyente'));
    });
  });

  group('umbrales configurables', () {
    test('provisionales por defecto', () {
      const t = ComparisonThresholds.provisional;
      expect(t.isProvisional, isTrue);
      expect(t.dminMeters, 1000);
      expect(t.normalMaxPercent, 3);
      expect(t.observationMaxPercent, 5);
      expect(t.warningMaxPercent, 10);
      expect(t.shortNormalMaxMeters, 50);
      expect(t.shortObservationMaxMeters, 100);
    });
    test('se pueden cambiar', () {
      const e = ComparisonEngine(
          thresholds:
              ComparisonThresholds(dminMeters: 500, normalMaxPercent: 1));
      final r = e.compare(
          distance1Meters: 1000,
          distance2Meters: 980,
          quality1: GpsQuality.buena,
          quality2: GpsQuality.buena);
      expect(r.status, ComparisonStatus.observacion); // 2 % > 1 %
      expect(
          e
              .compare(
                  distance1Meters: 600,
                  distance2Meters: 400,
                  quality1: GpsQuality.buena,
                  quality2: GpsQuality.buena)
              .shortTrip,
          isFalse);
    });
  });
}
