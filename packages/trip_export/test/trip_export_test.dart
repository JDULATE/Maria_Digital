import 'dart:convert';

import 'package:test/test.dart';
import 'package:trip_domain/trip_domain.dart';
import 'package:trip_export/trip_export.dart';

TripSummary mk({
  String id = 'trip-1',
  int start = 1700000000000,
  int amount = 123456789,
  String cat = 'regular_sedan',
  String q = 'buena',
  bool valid = true,
  List<String> anomalies = const [],
  double dist = 12345.6,
}) =>
    TripSummary(
      tripId: id,
      startedAtMs: start,
      finishedAtMs: start + 3725000,
      durationSeconds: 3725,
      distanceMeters: dist,
      amountCents: amount,
      tariffCategory: cat,
      tariffPackageId: 'cr_aresep',
      tariffPackageVersion: '2026.1',
      gpsQuality: q,
      acceptedSamples: 100,
      rejectedSamples: 3,
      anomalyCodes: anomalies,
      hasLongGap: false,
      integrityHash: 'abc123',
      integrityValid: valid,
    );

void main() {
  group('dinero', () {
    test('miles y decimales desde centavos enteros', () {
      expect(formatColones(0), '₡0,00');
      expect(formatColones(5), '₡0,05');
      expect(formatColones(100), '₡1,00');
      expect(formatColones(99999), '₡999,99');
      expect(formatColones(123456), '₡1.234,56');
      expect(formatColones(123456789), '₡1.234.567,89');
      expect(formatColones(100000000), '₡1.000.000,00');
      expect(formatColones(-123456), '-₡1.234,56');
    });
    test('sin pérdida de precisión en enteros grandes', () {
      expect(formatColones(9007199254740993), '₡90.071.992.547.409,93');
    });
  });

  group('recibo', () {
    test('contenido y formato', () {
      final t = Receipt(mk()).toText();
      expect(t, contains('ID de viaje: trip-1'));
      expect(t, contains('Inicio: 2023-11-14 16:13:20 (UTC-06:00)'));
      expect(t, contains('Duración: 01:02:05'));
      expect(t, contains('Distancia: 12,35 km'));
      expect(t, contains('Importe: ₡1.234.567,89'));
      expect(t, contains('Paquete tarifario: cr_aresep'));
      expect(t, contains('Versión del paquete: 2026.1'));
      expect(t, contains('Calidad GPS: buena'));
      expect(t, contains('Integridad: verificada'));
      expect(t, contains(receiptDisclaimer));
      expect(
        receiptDisclaimer,
        'PROTOTIPO / INFORMATIVO — no sustituye el taxímetro oficial '
        'autorizado; una discrepancia no es prueba de fraude',
      );
    });
    test('reproducible byte a byte', () {
      final a = utf8.encode(Receipt(mk()).toText());
      final b = utf8.encode(Receipt(mk()).toText());
      expect(a, b);
      // Un summary reconstruido desde mapa produce el mismo recibo.
      final r = TripSummary.fromMap(mk().toMap());
      expect(Receipt(r).toText(), Receipt(mk()).toText());
    });
    test('integridad inválida y cambios producen texto distinto', () {
      expect(Receipt(mk(valid: false)).toText(), contains('NO verificada'));
      expect(
        Receipt(mk(amount: 1)).toText() == Receipt(mk()).toText(),
        isFalse,
      );
    });
    test('offset configurable', () {
      expect(
        Receipt(mk(), utcOffsetMinutes: 0).toText(),
        contains('2023-11-14 22:13:20 (UTC+00:00)'),
      );
    });
  });

  group('filtros', () {
    final trips = [
      mk(id: 'a', start: 1000, cat: 'x', q: 'buena', valid: true),
      mk(id: 'b', start: 2000, cat: 'y', q: 'degradada', valid: false),
      mk(id: 'c', start: 3000, cat: 'x', q: 'degradada', valid: true),
    ];
    List<String> ids(TripHistoryFilter f) =>
        f.apply(trips).map((t) => t.tripId).toList();
    test('sin filtro devuelve todo', () {
      expect(ids(const TripHistoryFilter()), ['a', 'b', 'c']);
    });
    test('rango inclusivo', () {
      expect(ids(const TripHistoryFilter(fromMs: 2000)), ['b', 'c']);
      expect(ids(const TripHistoryFilter(toMs: 2000)), ['a', 'b']);
      expect(ids(const TripHistoryFilter(fromMs: 2000, toMs: 2000)), ['b']);
      expect(ids(const TripHistoryFilter(fromMs: 5000)), isEmpty);
    });
    test('categoría, calidad, integridad y combinación', () {
      expect(ids(const TripHistoryFilter(tariffCategory: 'x')), ['a', 'c']);
      expect(ids(const TripHistoryFilter(gpsQuality: 'degradada')), ['b', 'c']);
      expect(ids(const TripHistoryFilter(integrityValid: true)), ['a', 'c']);
      expect(ids(const TripHistoryFilter(integrityValid: false)), ['b']);
      expect(
        ids(
          const TripHistoryFilter(
            tariffCategory: 'x',
            gpsQuality: 'degradada',
            integrityValid: true,
          ),
        ),
        ['c'],
      );
    });
    test('no muta la entrada y el resultado no es modificable', () {
      final before = trips.map((t) => t.tripId).toList();
      final r = const TripHistoryFilter(tariffCategory: 'x').apply(trips);
      expect(trips.map((t) => t.tripId).toList(), before);
      expect(() => r.add(trips.first), throwsUnsupportedError);
    });
    test('historial de invitado vacío', () {
      expect(const TripHistoryFilter().apply([]), isEmpty);
    });
  });

  group('exportación JSON', () {
    test('esquema, claves ordenadas, sin trazas ni coordenadas', () {
      final s = exportTripJson(mk());
      final doc = jsonDecode(s) as Map<String, dynamic>;
      expect(doc['schema_version'], exportSchemaVersion);
      expect(doc.containsKey('profile'), isFalse);
      final trip = (doc['trips'] as List).single as Map<String, dynamic>;
      final keys = trip.keys.toList();
      expect(keys, [...keys]..sort());
      expect(doc.keys.toList(), [...doc.keys]..sort());
      expect(trip['amount_cents'], isA<int>());
      expect(trip['amount_cents'], 123456789);
      for (final k in trip.keys) {
        for (final w in ['lat', 'lng', 'lon_', 'coord', 'trace', 'route']) {
          expect(k.contains(w), isFalse, reason: '$k contiene $w');
        }
      }
      expect(trip.keys.toSet().difference(exportColumns.toSet()), isEmpty);
    });
    test('determinista', () {
      expect(exportHistoryJson([mk(), mk(id: 'z')]),
          exportHistoryJson([mk(), mk(id: 'z')]));
    });
    test('perfil excluido por defecto aunque se proporcione', () {
      final p =
          DriverProfile(name: 'Ana', plate: 'ABC-123', tariffCategory: 'x');
      final s = exportTripJson(mk(), profile: p);
      expect(s.contains('Ana'), isFalse);
      expect(s.contains('ABC-123'), isFalse);
      expect(s.contains('profile'), isFalse);
    });
    test('perfil incluido solo con opción explícita', () {
      final p =
          DriverProfile(name: 'Ana', plate: 'ABC-123', tariffCategory: 'x');
      final s = exportTripJson(
        mk(),
        profile: p,
        options: const ExportOptions(includeProfile: true),
      );
      final doc = jsonDecode(s) as Map<String, dynamic>;
      expect((doc['profile'] as Map)['name'], 'Ana');
    });
    test('historial vacío', () {
      final doc = jsonDecode(exportHistoryJson([])) as Map<String, dynamic>;
      expect(doc['trips'], isEmpty);
    });
  });

  group('exportación CSV', () {
    test('cabecera y fila', () {
      final s = exportHistoryCsv([
        mk(anomalies: ['a', 'b'])
      ]);
      final lines = s.split('\r\n');
      expect(lines[0], exportColumns.join(','));
      expect(lines[1], contains('trip-1,1700000000000'));
      expect(lines[1], contains(',a|b,'));
      expect(lines[2], '');
      expect(s.contains('profile_'), isFalse);
    });
    test('escapes de comillas, comas y saltos de línea', () {
      expect(csvEscape('simple'), 'simple');
      expect(csvEscape('a,b'), '"a,b"');
      expect(csvEscape('di "hola"'), '"di ""hola"""');
      expect(csvEscape('l1\nl2'), '"l1\nl2"');
      expect(csvEscape('l1\r\nl2'), '"l1\r\nl2"');
      final s = exportTripCsv(mk(id: 'x,"y"\nz'));
      expect(s, contains('"x,""y""\nz"'));
    });
    test('perfil solo con opción', () {
      final p = DriverProfile(name: 'Ana, "A"', tariffCategory: 'x');
      expect(exportTripCsv(mk(), profile: p).contains('Ana'), isFalse);
      final s = exportTripCsv(
        mk(),
        profile: p,
        options: const ExportOptions(includeProfile: true),
      );
      expect(s, contains('profile_name'));
      expect(s, contains('"Ana, ""A"""'));
    });
  });

  group('comparación manual', () {
    test('marcada como introducido manualmente', () {
      final e =
          ManualComparisonEntry(distanceMeters: 5000, amountCents: 300000);
      expect(e.source, 'introducido manualmente');
    });
    test('no altera el viaje propio', () {
      final own = mk(anomalies: ['q']);
      final snapshot = own.toMap();
      final snapJson = jsonEncode(snapshot);
      final r = compareManually(
        own,
        ManualComparisonEntry(distanceMeters: 20000, amountCents: 1),
      );
      expect(jsonEncode(own.toMap()), snapJson);
      expect(r.amountDeltaCents, 1 - own.amountCents);
      expect(r.distanceDeltaMeters, closeTo(20000 - own.distanceMeters, 1e-9));
      expect(r.source, 'introducido manualmente');
      expect(Receipt(own).toText(),
          Receipt(TripSummary.fromMap(snapshot)).toText());
    });
    test('valida entrada', () {
      expect(() => ManualComparisonEntry(distanceMeters: -1, amountCents: 0),
          throwsArgumentError);
      expect(() => ManualComparisonEntry(distanceMeters: 1, amountCents: -1),
          throwsArgumentError);
      expect(
          () =>
              ManualComparisonEntry(distanceMeters: double.nan, amountCents: 0),
          throwsArgumentError);
    });
  });

  group('DriverProfile', () {
    test('invitado es null; perfil mínimo válido', () {
      const DriverProfile? guest = null;
      expect(guest, isNull);
      final p = DriverProfile(tariffCategory: 'regular_sedan');
      expect(p.name, isNull);
      expect(p.plate, isNull);
    });
    test('validación', () {
      expect(() => DriverProfile(tariffCategory: ' '), throwsArgumentError);
      expect(() => DriverProfile(tariffCategory: 'x', name: ' '),
          throwsArgumentError);
      expect(() => DriverProfile(tariffCategory: 'x', plate: 'a b'),
          throwsArgumentError);
      expect(() => DriverProfile(tariffCategory: 'x', vehicleYear: 1900),
          throwsArgumentError);
      expect(
          DriverProfile(
                  tariffCategory: 'x', plate: 'BCD-123', vehicleYear: 2020)
              .validate(),
          isEmpty);
    });
    test('copyWith y borrado', () {
      final p =
          DriverProfile(name: 'Ana', plate: 'ABC123', tariffCategory: 'x');
      final q = p.copyWith(tariffCategory: 'y');
      expect(q.name, 'Ana');
      expect(q.tariffCategory, 'y');
      expect(p.tariffCategory, 'x');
      expect(p.copyWith(clearName: true).name, isNull);
      expect(p.copyWith(clearPlate: true).plate, isNull);
      expect(() => p.copyWith(plate: 'no valida!'), throwsArgumentError);
      expect(p.copyWith(), p);
      expect(p.copyWith().hashCode, p.hashCode);
    });
  });
}
