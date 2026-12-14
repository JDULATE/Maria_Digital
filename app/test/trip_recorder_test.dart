import 'package:fare_engine/fare_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maria_digital/trip_recorder.dart';
import 'package:maria_digital/trip_integrity.dart';

import 'fake_location.dart';

void main() {
  test('no pide GPS hasta iniciar y lo libera al detener', () async {
    final f = FakeLocationProvider();
    final r = TripRecorder(provider: f, frontierSpeedKph: 12, onUpdate: (_) {});
    expect(f.updating, isFalse);
    expect(await r.start(), StartResult.ok);
    expect(f.updating, isTrue);
    await r.stop();
    expect(f.updating, isFalse);
  });

  test('permiso denegado o GPS apagado: no inicia y no abre el stream',
      () async {
    final f = FakeLocationProvider()..granted = false;
    final r = TripRecorder(provider: f, frontierSpeedKph: 12, onUpdate: (_) {});
    expect(await r.start(), StartResult.permissionDenied);
    f.granted = true;
    f.enabled = false;
    expect(await r.start(), StartResult.locationDisabled);
    expect(f.startCalls, 0);
  });

  test('acumula distancia (~111 m por 0.001° de latitud) y demora', () async {
    final f = FakeLocationProvider();
    final r = TripRecorder(provider: f, frontierSpeedKph: 12, onUpdate: (_) {});
    await r.start();
    for (var i = 0; i < 10; i++) {
      f.emit(9.9329 + i * 0.0001, -84.0829, i * 1000, speed: 11); // ~11 m/s
    }
    // 5 s detenido (velocidad 0 < frontera)
    for (var i = 10; i < 15; i++) {
      f.emit(9.9329 + 9 * 0.0001, -84.0829, i * 1000, speed: 0);
    }
    final s = await r.stop();
    expect(s.distanceMeters, greaterThan(90));
    expect(s.distanceMeters, lessThan(120));
    expect(s.waitingSeconds, inInclusiveRange(4, 6));
    expect(s.trace, isNotEmpty);
    expect(s.gpsQuality, 'buena');
  });

  test('muestra con baja precisión se rechaza y baja la calidad', () async {
    final f = FakeLocationProvider();
    final r = TripRecorder(provider: f, frontierSpeedKph: 12, onUpdate: (_) {});
    await r.start();
    f.emit(9.9329, -84.0829, 0);
    for (var i = 1; i < 6; i++) {
      f.emit(9.9339, -84.0829, i * 1000, acc: 200);
    }
    final s = await r.stop();
    expect(s.rejectedSamples, 5);
    expect(s.gpsQuality, 'no_disponible');
  });

  test('ubicación simulada queda registrada como código, no como acusación',
      () async {
    final f = FakeLocationProvider();
    final r = TripRecorder(provider: f, frontierSpeedKph: 12, onUpdate: (_) {});
    await r.start();
    f.emit(9.9329, -84.0829, 0, mocked: true);
    f.emit(9.9330, -84.0829, 1000);
    final s = await r.stop();
    expect(s.reasonCodes, contains('mocked_location'));
  });

  test('cadena de integridad sellada es válida y cambia con los datos',
      () async {
    final f = FakeLocationProvider();
    final r = TripRecorder(provider: f, frontierSpeedKph: 12, onUpdate: (_) {});
    await r.start();
    for (var i = 0; i < 4; i++) {
      f.emit(9.9329 + i * 0.0001, -84.0829, i * 1000);
    }
    await r.stop();
    final a = sealTrip(
        tripId: 'T',
        samples: r.samples,
        endedAtMs: 9,
        amountCents: 100,
        distanceMeters: 30);
    final b = sealTrip(
        tripId: 'T',
        samples: r.samples,
        endedAtMs: 9,
        amountCents: 101,
        distanceMeters: 30);
    expect(a.valid, isTrue);
    expect(a.lastHash, isNotNull);
    expect(a.lastHash, isNot(b.lastHash));
  });

  test('viaje corto paga el mínimo; el medidor sube solo tras superarlo',
      () async {
    final meter = const FareMeter();
    final pkg = ReferenceTariffPackages.regularSedan;
    const now = 1800000000000;
    final f = FakeLocationProvider();
    final r = TripRecorder(provider: f, frontierSpeedKph: 12, onUpdate: (_) {});
    await r.start();
    // ~10 m/s en línea recta: 0,0001° lat ≈ 11,1 m por segundo
    for (var i = 0; i < 30; i++) {
      f.emit(9.9329 + i * 0.0001, -84.0829, i * 1000, speed: 11);
    }
    final shortTrip = await r.stop();
    final b1 = meter.calculate(
        package: pkg, segments: shortTrip.fareSegments, nowMs: now);
    expect(b1.displayedCents, 87000); // ~320 m: mínimo
    expect(b1.aboveMinimum, isFalse);

    final f2 = FakeLocationProvider();
    final r2 =
        TripRecorder(provider: f2, frontierSpeedKph: 12, onUpdate: (_) {});
    await r2.start();
    for (var i = 0; i < 200; i++) {
      f2.emit(9.9329 + i * 0.0001, -84.0829, i * 1000, speed: 11);
    }
    final longTrip = await r2.stop();
    final b2 = meter.calculate(
        package: pkg, segments: longTrip.fareSegments, nowMs: now);
    expect(b2.aboveMinimum, isTrue); // ~2,2 km
    expect(b2.roundedCents, greaterThan(87000));
    expect(b2.roundedCents % 1000, 0);
  });

  test('vacío largo de señal no genera tramos cobrables', () async {
    final f = FakeLocationProvider();
    final r = TripRecorder(provider: f, frontierSpeedKph: 12, onUpdate: (_) {});
    await r.start();
    f.emit(9.9329, -84.0829, 0);
    f.emit(9.9330, -84.0829, 1000); // tramo válido (~11 m)
    f.emit(9.9331, -84.0829, 601000); // 10 min después: no medido
    final s = await r.stop();
    expect(s.fareSegments.length, 1);
  });
}
