import 'package:trip_domain/trip_domain.dart';

/// Filtro puro del historial. Campos nulos = sin restricción.
class TripHistoryFilter {
  /// Inicio mínimo (inclusive), ms epoch.
  final int? fromMs;

  /// Inicio máximo (inclusive), ms epoch.
  final int? toMs;
  final String? tariffCategory;
  final String? gpsQuality;

  /// Si es true solo viajes con integridad válida; false solo inválida.
  final bool? integrityValid;

  const TripHistoryFilter({
    this.fromMs,
    this.toMs,
    this.tariffCategory,
    this.gpsQuality,
    this.integrityValid,
  });

  bool matches(TripSummary t) {
    if (fromMs != null && t.startedAtMs < fromMs!) return false;
    if (toMs != null && t.startedAtMs > toMs!) return false;
    if (tariffCategory != null && t.tariffCategory != tariffCategory) {
      return false;
    }
    if (gpsQuality != null && t.gpsQuality != gpsQuality) return false;
    if (integrityValid != null && t.integrityValid != integrityValid) {
      return false;
    }
    return true;
  }

  /// Devuelve una lista nueva (no modifica la entrada), orden original.
  List<TripSummary> apply(List<TripSummary> trips) =>
      List.unmodifiable(trips.where(matches));
}
