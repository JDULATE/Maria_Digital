import 'package:trip_domain/trip_domain.dart';

/// Datos de otra persona introducidos manualmente. Nunca se mezclan con el
/// viaje propio.
class ManualComparisonEntry {
  static const String sourceLabel = 'introducido manualmente';

  final double distanceMeters;
  final int amountCents;

  ManualComparisonEntry({
    required this.distanceMeters,
    required this.amountCents,
  }) {
    if (distanceMeters.isNaN ||
        distanceMeters.isInfinite ||
        distanceMeters < 0) {
      throw ArgumentError('distancia inválida');
    }
    if (amountCents < 0) throw ArgumentError('monto inválido');
  }

  String get source => sourceLabel;
}

/// Resultado informativo de comparar; no es prueba de fraude.
class ManualComparisonResult {
  final String tripId;
  final double distanceDeltaMeters; // otro - propio
  final int amountDeltaCents; // otro - propio
  final String source;
  const ManualComparisonResult({
    required this.tripId,
    required this.distanceDeltaMeters,
    required this.amountDeltaCents,
    required this.source,
  });
}

/// Función pura: compara sin modificar [own]. Devuelve diferencias.
ManualComparisonResult compareManually(
  TripSummary own,
  ManualComparisonEntry other,
) {
  return ManualComparisonResult(
    tripId: own.tripId,
    distanceDeltaMeters: other.distanceMeters - own.distanceMeters,
    amountDeltaCents: other.amountCents - own.amountCents,
    source: other.source,
  );
}
