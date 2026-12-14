import 'comparison_thresholds.dart';

/// Calidad GPS de una medición.
enum GpsQuality { buena, degradada, insuficiente }

/// Estado de la comparación.
enum ComparisonStatus {
  normal,
  observacion,
  advertencia,
  discrepanciaAlta,
  noConcluyente,
}

/// Resultado de comparar dos mediciones.
class ComparisonResult {
  const ComparisonResult({
    required this.distance1Meters,
    required this.distance2Meters,
    required this.absoluteDifferenceMeters,
    required this.percentDifference,
    required this.status,
    required this.shortTrip,
    required this.quality1,
    required this.quality2,
    required this.message,
  });

  final double distance1Meters;
  final double distance2Meters;
  final double absoluteDifferenceMeters;

  /// null cuando no aplica (ambas distancias cero).
  final double? percentDifference;
  final ComparisonStatus status;

  /// true si max(D1, D2) < Dmin (clasificado por diferencia absoluta).
  final bool shortTrip;
  final GpsQuality quality1;
  final GpsQuality quality2;

  /// Texto en español; siempre aclara que no es prueba de fraude.
  final String message;
}

class ComparisonEngine {
  const ComparisonEngine({
    this.thresholds = ComparisonThresholds.provisional,
  });

  final ComparisonThresholds thresholds;

  /// Aviso que acompaña a todo resultado.
  static const String notFraudNotice =
      'Una discrepancia no es prueba de fraude: puede deberse a la señal GPS, '
      'al teléfono o a la ruta. Los umbrales son provisionales.';

  ComparisonResult compare({
    required double distance1Meters,
    required double distance2Meters,
    required GpsQuality quality1,
    required GpsQuality quality2,
  }) {
    _check(distance1Meters, 'distance1Meters');
    _check(distance2Meters, 'distance2Meters');

    final diff = (distance1Meters - distance2Meters).abs();
    final maxD =
        distance1Meters > distance2Meters ? distance1Meters : distance2Meters;
    final double? pct = maxD == 0 ? null : diff / maxD * 100;
    final short = maxD < thresholds.dminMeters;

    final ComparisonStatus status;
    if (quality1 == GpsQuality.insuficiente ||
        quality2 == GpsQuality.insuficiente) {
      status = ComparisonStatus.noConcluyente;
    } else if (short) {
      if (diff <= thresholds.shortNormalMaxMeters) {
        status = ComparisonStatus.normal;
      } else if (diff <= thresholds.shortObservationMaxMeters) {
        status = ComparisonStatus.observacion;
      } else {
        status = ComparisonStatus.advertencia;
      }
    } else {
      // Se compara diff*100 con umbral*max para evitar error de redondeo
      // en los límites exactos.
      final scaled = diff * 100;
      if (scaled <= thresholds.normalMaxPercent * maxD) {
        status = ComparisonStatus.normal;
      } else if (scaled <= thresholds.observationMaxPercent * maxD) {
        status = ComparisonStatus.observacion;
      } else if (scaled <= thresholds.warningMaxPercent * maxD) {
        status = ComparisonStatus.advertencia;
      } else {
        status = ComparisonStatus.discrepanciaAlta;
      }
    }

    return ComparisonResult(
      distance1Meters: distance1Meters,
      distance2Meters: distance2Meters,
      absoluteDifferenceMeters: diff,
      percentDifference: pct,
      status: status,
      shortTrip: short,
      quality1: quality1,
      quality2: quality2,
      message: _message(status, diff, pct, short, quality1, quality2),
    );
  }

  static void _check(double v, String name) {
    if (v.isNaN || v.isInfinite || v < 0) {
      throw ArgumentError.value(
          v, name, 'La distancia debe ser un número finito y no negativo.');
    }
  }

  static String _q(GpsQuality q) => switch (q) {
        GpsQuality.buena => 'buena',
        GpsQuality.degradada => 'degradada',
        GpsQuality.insuficiente => 'insuficiente',
      };

  String _message(ComparisonStatus s, double diff, double? pct, bool short,
      GpsQuality q1, GpsQuality q2) {
    final d = '${diff.toStringAsFixed(1)} m'
        '${pct == null ? '' : ' (${pct.toStringAsFixed(1)} %)'}';
    final quality = 'Calidad GPS: medición 1 ${_q(q1)}, medición 2 ${_q(q2)}.';
    final head = switch (s) {
      ComparisonStatus.noConcluyente =>
        'Resultado no concluyente: la calidad GPS de al menos una medición '
            'fue insuficiente, por lo que no se puede comparar.',
      ComparisonStatus.normal =>
        'Las mediciones son similares. Diferencia: $d.',
      ComparisonStatus.observacion =>
        'Hay una pequeña diferencia entre las mediciones, registrada para '
            'referencia. Diferencia: $d.',
      ComparisonStatus.advertencia =>
        'Las mediciones difieren de forma notable. Diferencia: $d. '
            'Revise la calidad de ambas mediciones.',
      ComparisonStatus.discrepanciaAlta =>
        'Las mediciones difieren de forma considerable. Diferencia: $d. '
            'Se recomienda revisar las trazas de ambos viajes.',
    };
    final shortNote = short && s != ComparisonStatus.noConcluyente
        ? ' Viaje corto: se clasificó por diferencia absoluta.'
        : '';
    return '$head$shortNote $quality $notFraudNotice';
  }
}
