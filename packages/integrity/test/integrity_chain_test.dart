import 'package:integrity/integrity.dart';
import 'package:test/test.dart';

void main() {
  group('IntegrityChain - cadena SHA-256 válida', () {
    test('cadena vacía es válida', () {
      final result = IntegrityChain.verifyChain(<ChainRecord>[]);

      expect(result.isValid, isTrue);
      expect(result.recordsVerified, equals(0));
    });

    test('un solo registro con hash previo vacío es válido', () {
      final record = IntegrityChain.gpsSampleRecord(
        tripId: 'trip-1',
        sequence: 1,
        timestampMs: 1000,
        content: {'lat': 9.9329, 'lon': -84.0829},
        previousHash: '',
      );
      IntegrityChain.sealRecord(record);

      final result = IntegrityChain.verifyChain([record]);

      expect(result.isValid, isTrue);
      expect(result.recordsVerified, equals(1));
      expect(record.currentHash, isNotNull);
      expect(record.currentHash, isNotEmpty);
    });

    test('cadena de múltiples registros se encadena correctamente', () {
      final records = <ChainRecord>[];
      String prevHash = '';

      for (int i = 1; i <= 5; i++) {
        final record = IntegrityChain.gpsSampleRecord(
          tripId: 'trip-1',
          sequence: i,
          timestampMs: 1000 * i,
          content: {'seq': i, 'lat': 9.9329 + i * 0.0001},
          previousHash: prevHash,
        );
        IntegrityChain.sealRecord(record);
        prevHash = record.currentHash!;
        records.add(record);
      }

      final result = IntegrityChain.verifyChain(records);

      expect(result.isValid, isTrue);
      expect(result.recordsVerified, equals(5));
      expect(result.firstInvalidIndex, equals(-1));
    });
  });

  group('IntegrityChain - detección de manipulación', () {
    test('alterar el hash actual de un registro invalida la cadena', () {
      final record = IntegrityChain.gpsSampleRecord(
        tripId: 'trip-1',
        sequence: 1,
        timestampMs: 1000,
        content: {'lat': 9.9329},
        previousHash: '',
      );
      IntegrityChain.sealRecord(record);

      // Alterar el hash después de sellar
      record.currentHash = 'hash_falso_12345';

      final result = IntegrityChain.verifyChain([record]);

      expect(result.isValid, isFalse);
      expect(result.firstInvalidIndex, equals(0));
      expect(result.message, contains('no coincide'));
    });

    test('alterar el contenido de un registro invalida el hash', () {
      final record = IntegrityChain.gpsSampleRecord(
        tripId: 'trip-1',
        sequence: 1,
        timestampMs: 1000,
        content: {'lat': 9.9329},
        previousHash: '',
      );
      IntegrityChain.sealRecord(record);

      // Cambiar el contenido sin recalcular hash
      record.content['lat'] = 99.9999;

      final result = IntegrityChain.verifyChain([record]);

      expect(result.isValid, isFalse);
      expect(result.firstInvalidIndex, equals(0));
    });

    test('romper el encadenamiento entre registros invalida la cadena', () {
      final records = <ChainRecord>[];
      String prevHash = '';

      for (int i = 1; i <= 3; i++) {
        final record = IntegrityChain.gpsSampleRecord(
          tripId: 'trip-1',
          sequence: i,
          timestampMs: 1000 * i,
          content: {'seq': i},
          previousHash: prevHash,
        );
        IntegrityChain.sealRecord(record);
        prevHash = record.currentHash!;
        records.add(record);
      }

      // Alterar el hash previo del segundo registro
      records[1].previousHash = 'hash_invalido';

      final result = IntegrityChain.verifyChain(records);

      expect(result.isValid, isFalse);
      expect(result.firstInvalidIndex, equals(1));
    });

    test('primer registro con hash previo no vacío es inválido', () {
      final record = IntegrityChain.gpsSampleRecord(
        tripId: 'trip-1',
        sequence: 1,
        timestampMs: 1000,
        content: {'lat': 9.9329},
        previousHash: 'hash_previo_invalido', // debería ser vacío
      );
      IntegrityChain.sealRecord(record);

      final result = IntegrityChain.verifyChain([record]);

      expect(result.isValid, isFalse);
      expect(result.firstInvalidIndex, equals(0));
    });
  });

  group('CanonicalSerialization - determinismo', () {
    test('mismo contenido produce mismo JSON canónico', () {
      final a = CanonicalSerialization.serializeEvent(
        schemaVersion: 1,
        tripId: 'trip-1',
        sequence: 1,
        eventType: 'gps_sample',
        timestampMs: 1000,
        content: {'lat': 9.9329, 'lon': -84.0829, 'acc': 5.0},
        previousHash: '',
      );
      final b = CanonicalSerialization.serializeEvent(
        schemaVersion: 1,
        tripId: 'trip-1',
        sequence: 1,
        eventType: 'gps_sample',
        timestampMs: 1000,
        content: {'lon': -84.0829, 'lat': 9.9329, 'acc': 5.0}, // claves en orden diferente
        previousHash: '',
      );

      expect(a, equals(b));
    });

    test('números decimales se serializan con precisión fija', () {
      final serialized = CanonicalSerialization.serializeEvent(
        schemaVersion: 1,
        tripId: 'trip-1',
        sequence: 1,
        eventType: 'gps_sample',
        timestampMs: 1000,
        content: {'lat': 9.9329000001},
        previousHash: '',
      );

      expect(serialized, contains('"lat":9.932900'));
    });
  });
}
