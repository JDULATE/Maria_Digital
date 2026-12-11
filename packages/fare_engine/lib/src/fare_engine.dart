import 'tariff_package.dart';

/// Motor tarifario determinista.
///
/// Calcula el importe de un viaje basado en:
/// - Tarifa banderazo (primer kilómetro, siempre aplicada)
/// - Tarifa variable (kilómetros adicionales al primero)
/// - Tarifa de demora (tiempo cuando velocidad < frontera)
///
/// Toda la aritmética usa enteros (centavos de colón), nunca double para
/// dinero. El resultado es determinista: mismas entradas → mismo importe.
///
/// Fórmula (metodología ARESEP RE-0207-JD-2021, dual excluyente por segmento):
/// - Bruto = banderazo + max(0, distancia_m - 1000) × perKmCents / 1000
///   + tiempo_demora_s × perHourCents / 3600
/// - Redondeo según RoundingPolicy del paquete (múltiplo de ₡10 desde 01/07/2026)
class FareEngine {
  /// Calcula el importe del viaje en centavos de colón.
  ///
  /// [package] paquete tarifario (instantánea tomada al iniciar el viaje).
  /// [distanceMeters] distancia total aceptada en metros.
  /// [durationSeconds] duración total del viaje en segundos.
  /// [waitingSeconds] tiempo en demora (velocidad < frontera) en segundos.
  /// [nowMs] hora actual para verificar vigencia del paquete.
  int calculate({
    required TariffPackage package,
    required int distanceMeters,
    required int durationSeconds,
    required int waitingSeconds,
    required int nowMs,
  }) {
    // Verificar vigencia del paquete
    if (!package.isValidAt(nowMs)) {
      // Paquete vencido o no vigente: importe 0, indicar error al llamador
      return 0;
    }

    // Banderazo: siempre se aplica (cubre primer km)
    int subtotalCents = package.flagfallCents;

    // Tarifa variable: kilómetros adicionales al primero
    if (distanceMeters > 1000) {
      final additionalMeters = distanceMeters - 1000;
      // (metros_adicionales × centavos_por_km) / 1000 metros
      final distanceCharge = (additionalMeters * package.perKmCents) ~/ 1000;
      subtotalCents += distanceCharge;
    }

    // Tarifa de demora: tiempo cuando velocidad < frontera
    if (waitingSeconds > 0) {
      // (segundos_espera × centavos_por_hora) / 3600 segundos
      final waitingCharge = (waitingSeconds * package.perHourCents) ~/ 3600;
      subtotalCents += waitingCharge;
    }

    // Aplicar política de redondeo
    final rounded = package.roundingPolicy.round(subtotalCents);

    return rounded;
  }

  /// Calcula el importe bruto sin redondear (para transparencia y auditoría).
  int calculateSubtotal({
    required TariffPackage package,
    required int distanceMeters,
    required int waitingSeconds,
  }) {
    int subtotal = package.flagfallCents;
    if (distanceMeters > 1000) {
      subtotal += ((distanceMeters - 1000) * package.perKmCents) ~/ 1000;
    }
    if (waitingSeconds > 0) {
      subtotal += (waitingSeconds * package.perHourCents) ~/ 3600;
    }
    return subtotal;
  }

  /// Desglose del cálculo para mostrar al usuario o para recibo.
  FareCalculationBreakdown breakdown({
    required TariffPackage package,
    required int distanceMeters,
    required int durationSeconds,
    required int waitingSeconds,
    required int nowMs,
  }) {
    final valid = package.isValidAt(nowMs);
    int flagfall = 0;
    int distanceCharge = 0;
    int waitingCharge = 0;

    if (valid) {
      flagfall = package.flagfallCents;
      if (distanceMeters > 1000) {
        distanceCharge =
            ((distanceMeters - 1000) * package.perKmCents) ~/ 1000;
      }
      if (waitingSeconds > 0) {
        waitingCharge = (waitingSeconds * package.perHourCents) ~/ 3600;
      }
    }

    final subtotal = flagfall + distanceCharge + waitingCharge;
    final rounded = valid
        ? package.roundingPolicy.round(subtotal)
        : 0;

    return FareCalculationBreakdown(
      flagfallCents: flagfall,
      distanceChargeCents: distanceCharge,
      waitingChargeCents: waitingCharge,
      subtotalCents: subtotal,
      roundedCents: rounded,
      roundingPolicy: package.roundingPolicy,
      packageValid: valid,
    );
  }
}

/// Desglose del cálculo tarifario para recibo y transparencia.
class FareCalculationBreakdown {
  /// Centavos de colón de la tarifa banderazo.
  final int flagfallCents;

  /// Centavos de colón por distancia adicional (km > 1).
  final int distanceChargeCents;

  /// Centavos de colón por demora/tiempo de espera.
  final int waitingChargeCents;

  /// Subtotal antes de redondeo.
  final int subtotalCents;

  /// Importe final redondeado según política del paquete.
  final int roundedCents;

  /// Política de redondeo aplicada.
  final RoundingPolicy roundingPolicy;

  /// Si el paquete tarifario era vigente al calcular.
  final bool packageValid;

  FareCalculationBreakdown({
    required this.flagfallCents,
    required this.distanceChargeCents,
    required this.waitingChargeCents,
    required this.subtotalCents,
    required this.roundedCents,
    required this.roundingPolicy,
    required this.packageValid,
  });

  /// Importe en colones con decimales (solo para visualización, nunca para cálculo).
  String get displayAmount {
    final colones = roundedCents ~/ 100;
    final centavos = roundedCents % 100;
    return '₡$colones.${centavos.toString().padLeft(2, '0')}';
  }

  @override
  String toString() {
    return 'FareBreakdown(flagfall=$flagfallCents, distance=$distanceChargeCents, '
        'waiting=$waitingChargeCents, subtotal=$subtotalCents, rounded=$roundedCents)';
  }
}
