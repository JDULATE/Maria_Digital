/// Serialización canónica de registros para la cadena de integridad.
///
/// Reglas documentadas para que el hash sea determinista:
/// - JSON con claves ordenadas alfabéticamente.
/// - Números enteros sin decimales; decimales con precisión fija (6 cifras para coordenadas).
/// - Codificación UTF-8.
/// - Versión de esquema incluida en cada registro.
///
/// Esta serialización se usa para calcular SHA-256(registroCanonico || hashPrevio).
/// Nunca se modifica sin actualizar la versión del esquema y sin migrar registros existentes.
class CanonicalSerialization {
  static const int schemaVersion = 1;

  /// Serializa un evento de muestra o viaje a JSON canónico (String).
  static String serializeEvent({
    required int schemaVersion,
    required String tripId,
    required int sequence,
    required String eventType,
    required int timestampMs,
    required Map<String, dynamic> content,
    required String previousHash,
  }) {
    final orderedContent = _sortMapKeys(content);
    final Map<String, dynamic> record = {
      'schema': schemaVersion,
      'trip_id': tripId,
      'seq': sequence,
      'type': eventType,
      'ts': timestampMs,
      'content': orderedContent,
      'prev_hash': previousHash,
    };
    return _jsonEncodeSorted(record);
  }

  /// Serializa un resumen de viaje a JSON canónico.
  static String serializeTripSummary({
    required int schemaVersion,
    required String tripId,
    required int sequence,
    required int timestampMs,
    required Map<String, dynamic> content,
    required String previousHash,
  }) {
    return serializeEvent(
      schemaVersion: schemaVersion,
      tripId: tripId,
      sequence: sequence,
      eventType: 'trip_summary',
      timestampMs: timestampMs,
      content: content,
      previousHash: previousHash,
    );
  }

  /// Ordena recursivamente las claves de un mapa alfabéticamente.
  static Map<String, dynamic> _sortMapKeys(Map<String, dynamic> map) {
    final sorted = <String, dynamic>{};
    final keys = map.keys.toList()..sort();
    for (final key in keys) {
      final value = map[key];
      sorted[key] = _sortValue(value);
    }
    return sorted;
  }

  static dynamic _sortValue(dynamic value) {
    if (value is Map<String, dynamic>) {
      return _sortMapKeys(value);
    }
    if (value is List) {
      return value.map(_sortValue).toList();
    }
    return value;
  }

  /// Codifica un mapa a JSON con claves ordenadas y números deterministas.
  static String _jsonEncodeSorted(Map<String, dynamic> map) {
    final buffer = StringBuffer();
    buffer.write('{');
    final keys = map.keys.toList()..sort();
    for (int i = 0; i < keys.length; i++) {
      if (i > 0) buffer.write(',');
      buffer.write('"${_escapeString(keys[i])}":');
      buffer.write(_encodeValue(map[keys[i]]));
    }
    buffer.write('}');
    return buffer.toString();
  }

  static String _encodeValue(dynamic value) {
    if (value == null) return 'null';
    if (value is bool) return value ? 'true' : 'false';
    if (value is int) return value.toString();
    if (value is double) {
      // Precisión fija: 6 decimales para evitar variaciones de punto flotante.
      return value.toStringAsFixed(6);
    }
    if (value is String) return '"${_escapeString(value)}"';
    if (value is List) {
      final items = value.map(_encodeValue).join(',');
      return '[$items]';
    }
    if (value is Map) {
      return _jsonEncodeSorted(Map<String, dynamic>.from(value));
    }
    return '"${_escapeString(value.toString())}"';
  }

  static String _escapeString(String s) {
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final char = s[i];
      switch (char) {
        case '"':
          buffer.write(r'\"');
        case '\\':
          buffer.write(r'\\');
        case '\n':
          buffer.write(r'\n');
        case '\r':
          buffer.write(r'\r');
        case '\t':
          buffer.write(r'\t');
        default:
          final code = s.codeUnitAt(i);
          if (code < 0x20) {
            buffer.write('\\u${code.toRadixString(16).padLeft(4, '0')}');
          } else {
            buffer.write(char);
          }
      }
    }
    return buffer.toString();
  }
}
