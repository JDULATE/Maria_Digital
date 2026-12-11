/// Cadena de integridad local SHA-256 por viaje.
///
/// Para cada muestra o evento:
/// 1. Serializa una representación canónica.
/// 2. Incluye ID de viaje, secuencia, tipo de evento, marca de tiempo, contenido y hash previo.
/// 3. Calcula SHA-256(registroCanonico || hashPrevio).
/// 4. Persiste registro y hash en una transacción.
/// 5. Verifica la cadena al cargar y al exportar. Si falla, marca el viaje como integridad fallida;
///    nunca se repara ni reescribe la evidencia en silencio.
///
/// La cadena detecta ediciones accidentales o simples, pero NO es un sello de tiempo de un
/// tercero ni protege contra quien controla todo el dispositivo.
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'canonical_serialization.dart';

/// Resultado de la verificación de la cadena de integridad.
class IntegrityVerificationResult {
  /// La cadena es válida (todos los hashes coinciden).
  final bool isValid;

  /// Número de registros verificados.
  final int recordsVerified;

  /// Índice del primer registro con hash inválido (-1 si todos son válidos).
  final int firstInvalidIndex;

  /// Mensaje descriptivo del resultado.
  final String message;

  const IntegrityVerificationResult({
    required this.isValid,
    required this.recordsVerified,
    required this.firstInvalidIndex,
    required this.message,
  });
}

/// Un registro de la cadena (antes de calcular su hash).
class ChainRecord {
  /// ID del viaje al que pertenece.
  final String tripId;

  /// Secuencia dentro del viaje (empezando en 1).
  final int sequence;

  /// Tipo de evento (ej. 'gps_sample', 'trip_start', 'trip_end', 'anomaly').
  final String eventType;

  /// Marca de tiempo del evento (ms).
  final int timestampMs;

  /// Contenido del evento (datos serializables).
  final Map<String, dynamic> content;

  /// Hash del registro anterior en la cadena (vacío para el primero).
  String previousHash;

  /// Hash calculado de este registro (se llena al calcular).
  String? currentHash;

  ChainRecord({
    required this.tripId,
    required this.sequence,
    required this.eventType,
    required this.timestampMs,
    required this.content,
    required this.previousHash,
    this.currentHash,
  });
}

/// Gestor de la cadena de integridad SHA-256.
class IntegrityChain {
  static const int _schemaVersion = 1;

  /// Calcula el hash SHA-256 de un registro de cadena.
  static String calculateHash(ChainRecord record) {
    final canonical = CanonicalSerialization.serializeEvent(
      schemaVersion: _schemaVersion,
      tripId: record.tripId,
      sequence: record.sequence,
      eventType: record.eventType,
      timestampMs: record.timestampMs,
      content: record.content,
      previousHash: record.previousHash,
    );
    final bytes = utf8.encode(canonical);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Calcula y asigna el hash de un registro basado en el hash previo.
  static void sealRecord(ChainRecord record) {
    record.currentHash = calculateHash(record);
  }

  /// Verifica una lista de registros en orden. Devuelve el resultado de verificación.
  static IntegrityVerificationResult verifyChain(List<ChainRecord> records) {
    if (records.isEmpty) {
      return const IntegrityVerificationResult(
        isValid: true,
        recordsVerified: 0,
        firstInvalidIndex: -1,
        message: 'Cadena vacía (sin registros).',
      );
    }

    String expectedPreviousHash = '';
    for (int i = 0; i < records.length; i++) {
      final record = records[i];

      // El primer registro debe tener hash previo vacío.
      if (i == 0 && record.previousHash.isNotEmpty) {
        return IntegrityVerificationResult(
          isValid: false,
          recordsVerified: i,
          firstInvalidIndex: i,
          message: 'Registro inicial con hash previo no vacío.',
        );
      }

      // Los registros subsiguientes deben encadenar con el hash anterior.
      if (i > 0 && record.previousHash != expectedPreviousHash) {
        return IntegrityVerificationResult(
          isValid: false,
          recordsVerified: i,
          firstInvalidIndex: i,
          message: 'Hash previo no coincide en registro $i.',
        );
      }

      // Recalcular el hash actual y comparar.
      final expectedHash = calculateHash(record);
      if (record.currentHash != null && record.currentHash != expectedHash) {
        return IntegrityVerificationResult(
          isValid: false,
          recordsVerified: i,
          firstInvalidIndex: i,
          message: 'Hash actual no coincide en registro $i.',
        );
      }

      expectedPreviousHash = record.currentHash ?? expectedHash;
    }

    return IntegrityVerificationResult(
      isValid: true,
      recordsVerified: records.length,
      firstInvalidIndex: -1,
      message: 'Cadena de integridad válida (${records.length} registros).',
    );
  }

  /// Crea un registro de evento de muestra GPS para la cadena.
  static ChainRecord gpsSampleRecord({
    required String tripId,
    required int sequence,
    required int timestampMs,
    required Map<String, dynamic> content,
    required String previousHash,
  }) {
    return ChainRecord(
      tripId: tripId,
      sequence: sequence,
      eventType: 'gps_sample',
      timestampMs: timestampMs,
      content: content,
      previousHash: previousHash,
    );
  }

  /// Crea un registro de evento de viaje (inicio/fin/anomalía).
  static ChainRecord tripEventRecord({
    required String tripId,
    required int sequence,
    required String eventType,
    required int timestampMs,
    required Map<String, dynamic> content,
    required String previousHash,
  }) {
    return ChainRecord(
      tripId: tripId,
      sequence: sequence,
      eventType: eventType,
      timestampMs: timestampMs,
      content: content,
      previousHash: previousHash,
    );
  }
}
