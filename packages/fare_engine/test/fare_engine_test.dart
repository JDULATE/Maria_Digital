import 'package:fare_engine/fare_engine.dart';
import 'package:test/test.dart';

void main() {
  group('FareEngine - cálculo determinista', () {
    final engine = FareEngine();
    const nowMs = 1_777_270_400_000; // 27/10/2026 (vigencia RE-0139)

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
      // Redondeo a múltiplo de 10: 217500 es múltiplo de 10, no cambia
      final result = engine.calculate(
        package: ReferenceTariffPackages.regularSedan,
        distanceMeters: 2500,
        durationSeconds: 300,
        waitingSeconds: 0,
        nowMs: nowMs,
      );

      expect(result, equals(217500)); // ₡2175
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
      // Redondeo a múltiplo de 10: 442500 es múltiplo de 10
      final result = engine.calculate(
        package: ReferenceTariffPackages.regularSedan,
        distanceMeters: 3000,
        durationSeconds: 3600,
        waitingSeconds: 1800,
        nowMs: nowMs,
      );

      expect(result, equals(442500)); // ₡4425
    });
  });

  group('FareEngine - redondeo a múltiplo de ₡10', () {
    final engine = FareEngine();
    const nowMs = 1_777_270_400_000;

    test('redondeo hacia arriba cuando resto >= 5', () {
      // Subtotal que termina en 7: 87007 centavos → 87010
      // Para lograr esto: distancia tal que el subtotal termine en 7
      // Banderazo 87000 + distancia_cargo = ...7
      // Necesitamos distancia_cargo = ...7 centavos
      // additional_meters × 87000 / 1000 = additional_meters × 87
      // Si additional_meters = 1: 87 centavos → 87000 + 87 = 87087
      // Redondeo: 87087 → 87090 (resto 7 >= 5, subir a 90)
      final result = engine.calculate(
        package: ReferenceTariffPackages.regularSedan,
        distanceMeters: 1001, // 1 metro adicional
        durationSeconds: 0,
        waitingSeconds: 0,
        nowMs: nowMs,
      );

      // 87000 + 87 = 87087 → redondeo a 87090
      expect(result, equals(87090));
    });

    test('redondeo hacia abajo cuando resto < 5', () {
      // 1 metro adicional: 87 centavos. Pero para probar hacia abajo,
      // necesitamos un subtotal que termine en 1-4.
      // distanceMeters = 1000 + 1 = 1001: cargo = 87 → 87087 → 87090 (hacia arriba)
      // Probemos con una categoría diferente que tenga perKmCents que dé resto < 5
      // Regular adaptado: perKmCents = 78000. 1 m adicional = 78 centavos.
      // 78000 + 78 = 78078 → 78080 (resto 8 >= 5, hacia arriba)
      // Probemos con aeropuerto sedán: perKmCents = 75000. 1 m = 75 centavos.
      // 75000 + 75 = 75075 → 75080 (resto 5 >= 5, hacia arriba)
      // Probemos con un valor que dé resto 3: airport microbus perKm=75000, 2m = 150 cts
      // 75000 + 150 = 75150 → múltiplo de 10, no cambia
      // Probemos: 3 m adicionales = 225 centavos → 75225 → 75230 (resto 5, arriba)
      // Necesitamos resto 1-4: perKmCents=75000, 1m adicional = 75 cts, resto 5 → arriba
      // Vamos a usar demora para ajustar: aeropuerto adaptado no existe, usemos rural
      // Rural: perKmCents=96000, 1m = 96 cts → 96000+96=96096 → 96100 (resto 6, arriba)
      // Vamos a crear un caso específico con un paquete custom
      // 1 metro con perKm=12000: 12 cts → 10012 → 10010 (resto 2, abajo)
      final customPackage2 = const TariffPackage(
        id: 'test-custom2',
        version: '1.0',
        jurisdiction: 'Costa Rica',
        operationBase: 'regular',
        vehicleType: 'sedan',
        validFromMs: 0,
        authority: 'TEST',
        resolution: 'TEST',
        flagfallCents: 10000,
        perKmCents: 12000, // ₡120/km → 12 cts por metro
        perHourCents: 10000,
        frontierSpeedKph: 12.0,
        roundingPolicy: RoundingPolicy(
          mode: 'nearest_10',
          effectiveFromMs: 0,
          minDenominationCents: 10,
        ),
      );

      final result = engine.calculate(
        package: customPackage2,
        distanceMeters: 1001, // 1 metro adicional = 12 centavos
        durationSeconds: 0,
        waitingSeconds: 0,
        nowMs: nowMs,
      );

      // 10000 + 12 = 10012 → redondeo a 10010 (resto 2 < 5, bajar)
      expect(result, equals(10010));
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
    const nowMs = 1_777_270_400_000;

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
        nowMs: 1_777_270_400_000, // 27/10/2026
      );
      expect(result, greaterThan(0));
    });
  });

  group('FareEngine - determinismo', () {
    final engine = FareEngine();
    const nowMs = 1_777_270_400_000;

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
      expect(p.isValidAt(1_777_270_400_000), isTrue); // 27/10/2026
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
