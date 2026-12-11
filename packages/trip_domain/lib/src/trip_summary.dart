/// Resumen inmutable de un viaje completado.
///
/// Nada es editable: distancia, tiempo, ruta, tarifa aplicada ni total no se
/// pueden modificar ni durante ni después del viaje (regla 5 de AGENTS.md).
/// El viaje toma una instantánea del paquete tarifario al iniciar (Fase 3).
class TripSummary {
  /// Identificador único del viaje.
  final String tripId;

  /// Fecha y hora de inicio (ISO 8601, ms desde epoch).
  final int startedAtMs;

  /// Fecha y hora de finalización (ms desde epoch).
  final int finishedAtMs;

  /// Duración total en segundos.
  final int durationSeconds;

  /// Distancia total en metros (solo segmentos aceptados).
  final double distanceMeters;

  /// Importe calculado en centavos de colón (punto fijo, nunca double).
  /// Se llena en Fase 3 con el motor tarifario.
  final int amountCents;

  /// Categoría tarifaria aplicada (ej. "regular_sedan").
  final String tariffCategory;

  /// ID y versión del paquete tarifario usado (instantánea al iniciar).
  final String tariffPackageId;
  final String tariffPackageVersion;

  /// Calidad GPS general del viaje ("buena", "degradada", "no_disponible").
  final String gpsQuality;

  /// Número de muestras GPS aceptadas.
  final int acceptedSamples;

  /// Número de muestras rechazadas.
  final int rejectedSamples;

  /// Códigos de anomalía detectados durante el viaje.
  final List<String> anomalyCodes;

  /// Indica si hubo vacíos largos no medidos.
  final bool hasLongGap;

  /// Hash de integridad del último registro de la cadena (Fase 6).
  final String? integrityHash;

  /// Indica si la cadena de integridad verificó correctamente.
  final bool integrityValid;

  const TripSummary({
    required this.tripId,
    required this.startedAtMs,
    required this.finishedAtMs,
    required this.durationSeconds,
    required this.distanceMeters,
    required this.amountCents,
    required this.tariffCategory,
    required this.tariffPackageId,
    required this.tariffPackageVersion,
    required this.gpsQuality,
    required this.acceptedSamples,
    required this.rejectedSamples,
    required this.anomalyCodes,
    required this.hasLongGap,
    this.integrityHash,
    required this.integrityValid,
  });

  /// Crea una copia con campos actualizados (usado al finalizar el viaje).
  TripSummary copyWith({
    String? tripId,
    int? startedAtMs,
    int? finishedAtMs,
    int? durationSeconds,
    double? distanceMeters,
    int? amountCents,
    String? tariffCategory,
    String? tariffPackageId,
    String? tariffPackageVersion,
    String? gpsQuality,
    int? acceptedSamples,
    int? rejectedSamples,
    List<String>? anomalyCodes,
    bool? hasLongGap,
    String? integrityHash,
    bool? integrityValid,
  }) {
    return TripSummary(
      tripId: tripId ?? this.tripId,
      startedAtMs: startedAtMs ?? this.startedAtMs,
      finishedAtMs: finishedAtMs ?? this.finishedAtMs,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      amountCents: amountCents ?? this.amountCents,
      tariffCategory: tariffCategory ?? this.tariffCategory,
      tariffPackageId: tariffPackageId ?? this.tariffPackageId,
      tariffPackageVersion: tariffPackageVersion ?? this.tariffPackageVersion,
      gpsQuality: gpsQuality ?? this.gpsQuality,
      acceptedSamples: acceptedSamples ?? this.acceptedSamples,
      rejectedSamples: rejectedSamples ?? this.rejectedSamples,
      anomalyCodes: anomalyCodes ?? List<String>.from(this.anomalyCodes),
      hasLongGap: hasLongGap ?? this.hasLongGap,
      integrityHash: integrityHash ?? this.integrityHash,
      integrityValid: integrityValid ?? this.integrityValid,
    );
  }

  /// Convierte a mapa para serialización/almacenamiento.
  Map<String, dynamic> toMap() {
    return {
      'trip_id': tripId,
      'started_at_ms': startedAtMs,
      'finished_at_ms': finishedAtMs,
      'duration_seconds': durationSeconds,
      'distance_meters': distanceMeters,
      'amount_cents': amountCents,
      'tariff_category': tariffCategory,
      'tariff_package_id': tariffPackageId,
      'tariff_package_version': tariffPackageVersion,
      'gps_quality': gpsQuality,
      'accepted_samples': acceptedSamples,
      'rejected_samples': rejectedSamples,
      'anomaly_codes': anomalyCodes,
      'has_long_gap': hasLongGap ? 1 : 0,
      'integrity_hash': integrityHash,
      'integrity_valid': integrityValid ? 1 : 0,
    };
  }

  /// Crea un TripSummary desde un mapa (al cargar desde persistencia).
  factory TripSummary.fromMap(Map<String, dynamic> map) {
    return TripSummary(
      tripId: map['trip_id'] as String,
      startedAtMs: map['started_at_ms'] as int,
      finishedAtMs: map['finished_at_ms'] as int,
      durationSeconds: map['duration_seconds'] as int,
      distanceMeters: (map['distance_meters'] as num).toDouble(),
      amountCents: map['amount_cents'] as int,
      tariffCategory: map['tariff_category'] as String,
      tariffPackageId: map['tariff_package_id'] as String,
      tariffPackageVersion: map['tariff_package_version'] as String,
      gpsQuality: map['gps_quality'] as String,
      acceptedSamples: map['accepted_samples'] as int,
      rejectedSamples: map['rejected_samples'] as int,
      anomalyCodes: (map['anomaly_codes'] as List? ?? <dynamic>[])
          .cast<String>(),
      hasLongGap: (map['has_long_gap'] as int?) == 1,
      integrityHash: map['integrity_hash'] as String?,
      integrityValid: (map['integrity_valid'] as int?) == 1,
    );
  }

  @override
  String toString() {
    return 'TripSummary(tripId=$tripId, distance=${distanceMeters.toStringAsFixed(2)}m, '
        'amount=${amountCents / 100}₡, quality=$gpsQuality, integrity=$integrityValid)';
  }
}
