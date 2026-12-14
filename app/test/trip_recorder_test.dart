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
}
