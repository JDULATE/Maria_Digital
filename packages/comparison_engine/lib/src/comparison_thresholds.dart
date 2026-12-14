/// Umbrales de comparación.
///
/// PROVISIONALES: no son tolerancias legales ni intervalos de confianza
/// calibrados. Deben validarse con pruebas de campo (Fase 7). Un resultado
/// por encima de ellos NO prueba fraude.
class ComparisonThresholds {
  const ComparisonThresholds({
    this.dminMeters = 1000,
    this.normalMaxPercent = 3,
    this.observationMaxPercent = 5,
    this.warningMaxPercent = 10,
    this.shortNormalMaxMeters = 50,
    this.shortObservationMaxMeters = 100,
  })  : assert(dminMeters > 0),
        assert(normalMaxPercent >= 0),
        assert(observationMaxPercent >= normalMaxPercent),
        assert(warningMaxPercent >= observationMaxPercent),
        assert(shortNormalMaxMeters >= 0),
        assert(shortObservationMaxMeters >= shortNormalMaxMeters);

  /// Valores iniciales provisionales (masterprompt 7.2).
  static const ComparisonThresholds provisional = ComparisonThresholds();

  /// Indica siempre que estos valores no están validados en campo.
  bool get isProvisional => true;

  /// Piso de distancia: viajes con max(D1, D2) < Dmin se clasifican por
  /// diferencia absoluta.
  final double dminMeters;

  /// Largos: hasta este porcentaje (inclusive) es normal.
  final double normalMaxPercent;

  /// Largos: hasta este porcentaje (inclusive) es observación.
  final double observationMaxPercent;

  /// Largos: hasta este porcentaje (inclusive) es advertencia; más es alta.
  final double warningMaxPercent;

  /// Cortos: hasta estos metros (inclusive) es normal.
  final double shortNormalMaxMeters;

  /// Cortos: hasta estos metros (inclusive) es observación; más advertencia.
  final double shortObservationMaxMeters;
}
