import 'package:fare_engine/fare_engine.dart';
import 'package:test/test.dart';

void main() {
  group('FareEngine - cálculo determinista', () {
    final engine = FareEngine();
    const nowMs = 1_800_000_000_000; // 27/10/2026 (vigencia RE-0139)

    test('solo banderazo: distancia <= 1 km devuelve el banderazo', () {
      // Regular sedán: banderazo ₡870 = 87000 centavos
      final result = engine.calculate(
        package: ReferenceTariffPackages.regularSedan,
        distanceMeters: 500, // 0.5 km, dentro del primer km
        durationSeconds: 300,
        waitingSeconds: 0,
        nowMs: nowMs,
      );

      expect(result, equals(87000)); // ₡870
    });

    test('distancia adicional: banderazo + km extra', () {
      // 2.5 km total: banderazo (primer km) + 1.5 km adicionales
      // 1500 m adicionales × 87000 centavos/km / 1000 = 130500 centavos = ₡1305
      // Subtotal: 87000 + 130500 = 217500 centavos = ₡2175
      // Redondeo a múltiplo de ₡10: ₡2175 termina en ₡5 → sube a ₡2180
      final result = engine.calculate(
        package: ReferenceTariffPackages.regularSedan,
        distanceMeters: 2500,
        durationSeconds: 300,
        waitingSeconds: 0,
        nowMs: nowMs,
      );

      expect(result, equals(218000)); // ₡2180
    });

    test('demora: banderazo + tiempo de espera', () {
      // 0 km (vehículo detenido), 3600 segundos (1 hora) de demora
      // Demora: 3600 s × 363000 centavos/h / 3600 s = 363000 centavos = ₡3630
      // Subtotal: 87000 + 363000 = 450000 centavos = ₡4500
      final result = engine.calculate(
        package: ReferenceTariffPackages.regularSedan,
        distanceMeters: 100, // dentro del primer km
        durationSeconds: 3600,
        waitingSeconds: 3600,
        nowMs: nowMs,
      );

      expect(result, equals(450000)); // ₡4500
    });

    test('distancia + demora combinados', () {
      // 3 km total, 1800 s (30 min) de demora
      // Distancia: (3000-1000) × 87000 / 1000 = 174000 centavos = ₡1740
      // Demora: 1800 × 363000 / 3600 = 181500 centavos = ₡1815
      // Subtotal: 87000 + 174000 + 181500 = 442500 centavos = ₡4425
      // Redondeo a múltiplo de ₡10: ₡4425 termina en ₡5 → sube a ₡4430
      final result = engine.calculate(
        package: ReferenceTariffPackages.regularSedan,
        distanceMeters: 3000,
        durationSeconds: 3600,
        waitingSeconds: 1800,
        nowMs: nowMs,
      );

      expect(result, equals(443000)); // ₡4430
    });
  });

  group('FareEngine - redondeo a múltiplo de ₡10', () {
    final engine = FareEngine();
    const nowMs = 1_800_000_000_000;

    test('redondeo hacia arriba cuando el resto es >= ₡5', () {
      // 6 m adicionales = 6 * 87 = 522 centavos → 87522 → ₡880 (88000)
      final result = engine.calculate(
        package: ReferenceTariffPackages.regularSedan,
        distanceMeters: 1006,
        durationSeconds: 0,
        waitingSeconds: 0,
        nowMs: nowMs,
      );
      expect(result, equals(88000));
      expect(result % 1000, equals(0)); // siempre múltiplo de ₡10
    });

    test('redondeo hacia abajo cuando el resto es < ₡5', () {
      // 1 m adicional = 87 centavos → 87087 → ₡870 (87000)
      final result = engine.calculate(
        package: ReferenceTariffPackages.regularSedan,
        distanceMeters: 1001,
        durationSeconds: 0,
        waitingSeconds: 0,
        nowMs: nowMs,
      );
      expect(result, equals(87000));
    });

    test('exactamente la mitad (₡5) redondea hacia arriba', () {
      const p = RoundingPolicy(mode: 'nearest_10', effectiveFromMs: 0);
      expect(p.round(87500), equals(88000));
      expect(p.round(87499), equals(87000));
      expect(p.round(87000), equals(87000));
    });

    test('importe observado en el teléfono (₡1015,20) ahora es múltiplo de ₡10',
        () {
      const p = RoundingPolicy(mode: 'nearest_10', effectiveFromMs: 0);
      expect(p.round(101520), equals(102000));
    });

    test('subtotal ya múltiplo de 10 no cambia', () {
      final result = engine.calculate(
        package: ReferenceTariffPackages.regularSedan,
        distanceMeters: 1000, // exactamente 1 km, solo banderazo
        durationSeconds: 0,
        waitingSeconds: 0,
        nowMs: nowMs,
      );

      expect(result, equals(87000)); // ₡870, múltiplo de 10
    });
  });

  group('FareEngine - categorías de vehículo', () {
    final engine = FareEngine();
    const nowMs = 1_800_000_000_000;

    test('regular sedán: ₡870 banderazo, ₡870/km, ₡3630/h', () {
      final r = engine.breakdown(
        package: ReferenceTariffPackages.regularSedan,
        distanceMeters: 2000,
        durationSeconds: 3600,
        waitingSeconds: 0,
        nowMs: nowMs,
      );
      expect(r.flagfallCents, equals(87000));
      expect(r.distanceChargeCents, equals(87000)); // 1 km adicional
      expect(r.roundedCents, equals(174000)); // ₡1740
    });

    test('regular adaptado: ₡780 banderazo, ₡780/km, ₡3880/h', () {
      final r = engine.breakdown(
        package: ReferenceTariffPackages.regularAdapted,
        distanceMeters: 2000,
        durationSeconds: 3600,
        waitingSeconds: 0,
        nowMs: nowMs,
      );
      expect(r.flagfallCents, equals(78000));
      expect(r.distanceChargeCents, equals(78000));
      expect(r.roundedCents, equals(156000)); // ₡1560
    });

    test('regular rural: ₡960 banderazo, ₡960/km, ₡3920/h', () {
      final r = engine.breakdown(
        package: ReferenceTariffPackages.regularRural,
        distanceMeters: 2000,
        durationSeconds: 3600,
        waitingSeconds: 0,
        nowMs: nowMs,
      );
      expect(r.flagfallCents, equals(96000));
      expect(r.distanceChargeCents, equals(96000));
      expect(r.roundedCents, equals(192000)); // ₡1920
    });

    test('aeropuerto sedán: ₡750 banderazo, ₡750/km, ₡3810/h', () {
      final r = engine.breakdown(
        package: ReferenceTariffPackages.airportSedan,
        distanceMeters: 2000,
        durationSeconds: 3600,
        waitingSeconds: 0,
        nowMs: nowMs,
      );
      expect(r.flagfallCents, equals(75000));
      expect(r.distanceChargeCents, equals(75000));
      expect(r.roundedCents, equals(150000)); // ₡1500
    });

    test('aeropuerto microbús: ₡750 banderazo, ₡750/km, ₡4060/h', () {
      final r = engine.breakdown(
        package: ReferenceTariffPackages.airportMicrobus,
        distanceMeters: 2000,
        durationSeconds: 3600,
        waitingSeconds: 0,
        nowMs: nowMs,
      );
      expect(r.flagfallCents, equals(75000));
      expect(r.distanceChargeCents, equals(75000));
      expect(r.roundedCents, equals(150000)); // ₡1500
    });
  });

  group('FareEngine - vigencia del paquete', () {
    final engine = FareEngine();

    test('paquete vencido devuelve 0', () {
      final result = engine.calculate(
        package: ReferenceTariffPackages.regularSedan,
        distanceMeters: 5000,
        durationSeconds: 3600,
        waitingSeconds: 0,
        nowMs: 0, // antes de validFromMs
      );
      expect(result, equals(0));
    });

    test('paquete vigente calcula normalmente', () {
      final result = engine.calculate(
        package: ReferenceTariffPackages.regularSedan,
        distanceMeters: 1500,
        durationSeconds: 300,
        waitingSeconds: 0,
        nowMs: 1_800_000_000_000, // 27/10/2026
      );
      expect(result, greaterThan(0));
    });
  });

  group('FareEngine - determinismo', () {
    final engine = FareEngine();
    const nowMs = 1_800_000_000_000;

    test('mismas entradas producen mismo importe', () {
      const params = {
        'package': ReferenceTariffPackages.regularSedan,
        'distanceMeters': 3500,
        'durationSeconds': 1200,
        'waitingSeconds': 600,
        'nowMs': nowMs,
      };

      final r1 = engine.calculate(
        package: params['package'] as TariffPackage,
        distanceMeters: params['distanceMeters'] as int,
        durationSeconds: params['durationSeconds'] as int,
        waitingSeconds: params['waitingSeconds'] as int,
        nowMs: params['nowMs'] as int,
      );
      final r2 = engine.calculate(
        package: params['package'] as TariffPackage,
        distanceMeters: params['distanceMeters'] as int,
        durationSeconds: params['durationSeconds'] as int,
        waitingSeconds: params['waitingSeconds'] as int,
        nowMs: params['nowMs'] as int,
      );

      expect(r1, equals(r2));
    });
  });

  group('TariffPackage - modelo', () {
    test('isValidAt devuelve true dentro del rango', () {
      final p = ReferenceTariffPackages.regularSedan;
      expect(p.isValidAt(1_800_000_000_000), isTrue); // 27/10/2026
    });

    test('isValidAt devuelve false antes de validFrom', () {
      final p = ReferenceTariffPackages.regularSedan;
      expect(p.isValidAt(0), isFalse);
    });

    test('categoryKey genera clave legible', () {
      expect(ReferenceTariffPackages.regularSedan.categoryKey,
          equals('regular_sedan'));
      expect(ReferenceTariffPackages.airportMicrobus.categoryKey,
          equals('airport_microbus'));
    });

    test('byCategory busca paquete por clave', () {
      expect(ReferenceTariffPackages.byCategory('regular_sedan'),
          equals(ReferenceTariffPackages.regularSedan));
      expect(ReferenceTariffPackages.byCategory('inexistente'), isNull);
    });
  });
}
