import 'tariff_package.dart';

/// Tramo medido del viaje: distancia recorrida y tiempo transcurrido.
///
/// Enteros (milímetros y milisegundos) para que el cálculo sea exacto y
/// determinista; la capa de GPS convierte antes de construirlo.
class FareSegment {
  final int millimeters;
  final int milliseconds;
  const FareSegment({required this.millimeters, required this.milliseconds})
      : assert(millimeters >= 0),
        assert(milliseconds > 0);

  /// ¿Va por debajo de la velocidad frontera? (compara sin usar double:
  /// km/h = mm/ms × 3,6  <  frontera  ⇔  mm × 36 < frontera×10 × ms)
  bool isBelowFrontier(double frontierKph) =>
      millimeters * 36 < (frontierKph * 10).round() * milliseconds;
}

/// Desglose del medidor acumulativo.
class FareMeterBreakdown {
  /// Mínimo (banderazo) del paquete, en centavos.
  final int minimumCents;

  /// Acumulado por distancia (tramos sobre la velocidad frontera), centavos.
  final int distanceAccruedCents;

  /// Acumulado por demora (tramos bajo la velocidad frontera), centavos.
  final int waitingAccruedCents;

  /// Acumulado total sin piso ni redondeo, centavos (truncado).
  final int accruedCents;

  /// Valor mostrado antes de redondear: max(mínimo, acumulado).
  final int displayedCents;

  /// Importe final redondeado según la política del paquete.
  final int roundedCents;

  /// El acumulado ya superó al mínimo (el medidor empezó a subir).
  final bool aboveMinimum;

  final bool packageValid;

  const FareMeterBreakdown({
    required this.minimumCents,
    required this.distanceAccruedCents,
    required this.waitingAccruedCents,
    required this.accruedCents,
    required this.displayedCents,
    required this.roundedCents,
    required this.aboveMinimum,
    required this.packageValid,
  });
}

/// Medidor acumulativo (modelo de la maría):
/// - El valor del viaje se acumula desde cero.
/// - En cada tramo se cobra UNA sola cosa (excluyente): distancia a
///   `perKmCents` si va a o sobre la velocidad frontera, o tiempo a
///   `perHourCents` si va por debajo.
/// - Se muestra y cobra `max(mínimo, acumulado)`: un viaje corto paga el
///   mínimo, y el medidor solo sube cuando el acumulado lo supera.
/// - Redondeo del paquete al final.
///
/// ESTADO: modelo confirmado por el propietario (14/12/2026); su equivalencia
/// con la metodología ARESEP S-12/S-13 está PENDIENTE de revisión legal.
class FareMeter {
  const FareMeter();

  // Denominador común: centavos × 36.000.000
  //   distancia: mm × perKm / 1e6   = mm × perKm × 36 / 36e6
  //   tiempo:    ms × perHora / 3.6e6 = ms × perHora × 10 / 36e6
  static const int _den = 36000000;

  FareMeterBreakdown calculate({
    required TariffPackage package,
    required List<FareSegment> segments,
    required int nowMs,
  }) {
    if (!package.isValidAt(nowMs)) {
      return const FareMeterBreakdown(
        minimumCents: 0,
        distanceAccruedCents: 0,
        waitingAccruedCents: 0,
        accruedCents: 0,
        displayedCents: 0,
        roundedCents: 0,
        aboveMinimum: false,
        packageValid: false,
      );
    }
    var distNum = 0;
    var waitNum = 0;
    for (final s in segments) {
      if (s.isBelowFrontier(package.frontierSpeedKph)) {
        waitNum += s.milliseconds * package.perHourCents * 10;
      } else {
        distNum += s.millimeters * package.perKmCents * 36;
      }
    }
    final accrued = (distNum + waitNum) ~/ _den;
    final minimum = package.flagfallCents;
    final shown = accrued > minimum ? accrued : minimum;
    return FareMeterBreakdown(
      minimumCents: minimum,
      distanceAccruedCents: distNum ~/ _den,
      waitingAccruedCents: waitNum ~/ _den,
      accruedCents: accrued,
      displayedCents: shown,
      roundedCents: package.roundingPolicy.round(shown),
      aboveMinimum: accrued > minimum,
      packageValid: true,
    );
  }
}
