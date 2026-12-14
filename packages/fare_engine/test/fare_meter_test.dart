import 'package:fare_engine/fare_engine.dart';
import 'package:test/test.dart';

void main() {
  const meter = FareMeter();
  const now = 1_800_000_000_000;
  final pkg =
      ReferenceTariffPackages.regularSedan; // 870 / 870 por km / 3630 por h

  // 1 s a 36 km/h = 10 m → 10_000 mm
  List<FareSegment> moving(int meters) => [
        for (var i = 0; i < meters ~/ 10; i++)
          const FareSegment(millimeters: 10000, milliseconds: 1000)
      ];
  List<FareSegment> waiting(int seconds) => [
        for (var i = 0; i < seconds; i++)
          const FareSegment(millimeters: 0, milliseconds: 1000)
      ];

  test('viaje corto paga el mínimo', () {
    final b = meter.calculate(package: pkg, segments: moving(300), nowMs: now);
    expect(b.displayedCents, 87000);
    expect(b.roundedCents, 87000);
    expect(b.aboveMinimum, isFalse);
  });

  test('sin movimiento ni tiempo: mínimo', () {
    final b = meter.calculate(package: pkg, segments: const [], nowMs: now);
    expect(b.roundedCents, 87000);
  });

  test('a 1 km el acumulado iguala al mínimo; después sube', () {
    final at1 =
        meter.calculate(package: pkg, segments: moving(1000), nowMs: now);
    expect(at1.accruedCents, 87000);
    expect(at1.aboveMinimum, isFalse);
    final at2 =
        meter.calculate(package: pkg, segments: moving(2000), nowMs: now);
    expect(at2.accruedCents, 174000); // ₡1740
    expect(at2.roundedCents, 174000);
    expect(at2.aboveMinimum, isTrue);
  });

  test('la espera cuenta para alcanzar el mínimo y no se suma encima', () {
    // 10 min detenido = 600 s × 363000/3600 = 60500 centavos < 87000
    final b = meter.calculate(package: pkg, segments: waiting(600), nowMs: now);
    expect(b.accruedCents, 60500);
    expect(b.displayedCents, 87000);
    expect(b.aboveMinimum, isFalse);
    // 1 h detenida = 363000 > mínimo → sube
    final h =
        meter.calculate(package: pkg, segments: waiting(3600), nowMs: now);
    expect(h.displayedCents, 363000);
  });

  test('tramos excluyentes: lento cobra tiempo y no distancia', () {
    // 1 s a 5 km/h (1389 mm): bajo frontera → solo tiempo
    final b = meter.calculate(
        package: pkg,
        segments: const [FareSegment(millimeters: 1389, milliseconds: 1000)],
        nowMs: now);
    expect(b.distanceAccruedCents, 0);
    expect(b.waitingAccruedCents, 100); // 363000/3600 = 100,83 → 100
  });

  test('frontera exacta (12 km/h) cobra distancia', () {
    // 12 km/h = 3333,33 mm/s; 3334 mm en 1 s ≥ frontera
    expect(
        const FareSegment(millimeters: 3334, milliseconds: 1000)
            .isBelowFrontier(12.0),
        isFalse);
    expect(
        const FareSegment(millimeters: 3333, milliseconds: 1000)
            .isBelowFrontier(12.0),
        isTrue);
  });

  test('mixto: 3 km en marcha + 30 min detenido', () {
    final segs = [...moving(3000), ...waiting(1800)];
    final b = meter.calculate(package: pkg, segments: segs, nowMs: now);
    // 261000 + 181500 = 442500 → redondeo ₡10, mitad hacia arriba → 443000
    expect(b.accruedCents, 442500);
    expect(b.roundedCents, 443000);
    expect(b.roundedCents % 1000, 0);
  });

  test('paquete no vigente: importe 0 y marcado inválido', () {
    final b = meter.calculate(package: pkg, segments: moving(100), nowMs: 0);
    expect(b.packageValid, isFalse);
    expect(b.roundedCents, 0);
  });

  test('determinista y sin acumular errores de punto flotante', () {
    final segs = [...moving(5000), ...waiting(777)];
    final a = meter.calculate(package: pkg, segments: segs, nowMs: now);
    final b =
        meter.calculate(package: pkg, segments: List.of(segs), nowMs: now);
    expect(a.accruedCents, b.accruedCents);
    expect(a.roundedCents % 1000, 0);
  });
}
