import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:maria_digital/data/local_store.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:trip_domain/trip_domain.dart';
import 'package:trip_export/trip_export.dart';

TripSummary trip(String id, {int amount = 87000}) => TripSummary(
      tripId: id,
      startedAtMs: 1000,
      finishedAtMs: 2000,
      durationSeconds: 1,
      distanceMeters: 1234.5,
      amountCents: amount,
      tariffCategory: 'regular_sedan',
      tariffPackageId: 'pkg',
      tariffPackageVersion: '1',
      gpsQuality: 'buena',
      acceptedSamples: 3,
      rejectedSamples: 1,
      anomalyCodes: const ['a', 'b'],
      hasLongGap: false,
      integrityValid: true,
    );

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('guardar y recargar viajes conserva todos los campos', () async {
    final s = await SqliteStore.open(inMemoryDatabasePath);
    await s.addTrip(trip('T1'));
    final r = await s.loadTrips();
    expect(r.single.toMap(), trip('T1').toMap());
    await s.close();
  });

  test('un viaje existente no se sobrescribe (inmutable)', () async {
    final s = await SqliteStore.open(inMemoryDatabasePath);
    await s.addTrip(trip('T1'));
    await expectLater(s.addTrip(trip('T1', amount: 1)), throwsA(anything));
    expect((await s.loadTrips()).single.amountCents, 87000);
    await s.close();
  });

  test('borrar uno y borrar todo', () async {
    final s = await SqliteStore.open(inMemoryDatabasePath);
    await s.addTrip(trip('T1'));
    await s.addTrip(trip('T2'));
    await s.deleteTrip('T1');
    expect((await s.loadTrips()).map((t) => t.tripId), ['T2']);
    await s.deleteAllTrips();
    expect(await s.loadTrips(), isEmpty);
    await s.close();
  });

  test('CRUD del perfil y modo invitado', () async {
    final s = await SqliteStore.open(inMemoryDatabasePath);
    expect(await s.loadProfile(), isNull);
    final p = DriverProfile(
        name: 'Ana', plate: 'ABC-123', tariffCategory: 'regular_sedan');
    await s.saveProfile(p);
    expect(await s.loadProfile(), p);
    await s.saveProfile(p.copyWith(name: 'Bea'));
    expect((await s.loadProfile())!.name, 'Bea');
    await s.saveProfile(null);
    expect(await s.loadProfile(), isNull);
    await s.close();
  });

  test('reabrir una base v1 existente conserva datos (migración)', () async {
    final dir = await Directory.systemTemp.createTemp('md_test');
    final path = '${dir.path}/t.db';
    final s1 = await SqliteStore.open(path);
    await s1.addTrip(trip('T1'));
    await s1.close();
    final s2 = await SqliteStore.open(path);
    expect((await s2.loadTrips()).single.tripId, 'T1');
    await s2.close();
    await dir.delete(recursive: true);
  });
}
