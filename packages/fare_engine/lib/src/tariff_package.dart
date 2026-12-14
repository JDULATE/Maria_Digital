/// Paquete tarifario: reglas de cálculo representadas como datos.
///
/// Un viaje toma una instantánea del paquete al iniciar. Las importaciones
/// posteriores no alteran viajes activos ni finalizados.
///
/// Todos los importes están en centavos de colón (punto fijo, entero) para
/// evitar problemas de punto flotante binario con dinero.
class TariffPackage {
  /// Identificador único del paquete (ej. "RE-0139-IT-2026-regular").
  final String id;

  /// Versión del paquete (ej. "1.0").
  final String version;

  /// Jurisdicción (ej. "Costa Rica").
  final String jurisdiction;

  /// Base de operación (ej. "regular", "aeropuerto").
  final String operationBase;

  /// Tipo de vehículo (ej. "sedan", "adaptado", "rural", "microbus").
  final String vehicleType;

  /// Vigencia desde (ms desde epoch).
  final int validFromMs;

  /// Vigencia hasta (ms desde epoch, null = sin fecha límite).
  final int? validToMs;

  /// Autoridad emisora (ej. "ARESEP").
  final String authority;

  /// Resolución de origen (ej. "RE-0139-IT-2026").
  final String resolution;

  /// Tarifa banderazo: cubre el primer kilómetro o menos (centavos de colón).
  /// Según la metodología ARESEP, el banderazo corresponde a un viaje de
  /// un kilómetro o menos, no a un valor "por km" independiente.
  final int flagfallCents;

  /// Tarifa variable por kilómetro adicional al primero (centavos de colón).
  final int perKmCents;

  /// Tarifa de demora por hora de espera (centavos de colón por hora).
  /// Se aplica cuando el vehículo circula bajo la velocidad frontera.
  final int perHourCents;

  /// Velocidad frontera (km/h). Por debajo de esta velocidad se aplica
  /// demora en lugar de distancia. Históricamente ~12 km/h.
  final double frontierSpeedKph;

  /// Política de redondeo aplicable a los importes calculados.
  final RoundingPolicy roundingPolicy;

  /// Moneda (ej. "CRC").
  final String currency;

  /// Checksum o firma del paquete para verificación de integridad.
  final String? checksum;

  /// Estado de verificación del checksum.
  final bool checksumVerified;

  const TariffPackage({
    required this.id,
    required this.version,
    required this.jurisdiction,
    required this.operationBase,
    required this.vehicleType,
    required this.validFromMs,
    this.validToMs,
    required this.authority,
    required this.resolution,
    required this.flagfallCents,
    required this.perKmCents,
    required this.perHourCents,
    required this.frontierSpeedKph,
    required this.roundingPolicy,
    this.currency = 'CRC',
    this.checksum,
    this.checksumVerified = false,
  });

  /// Indica si el paquete está vigente en [atMs] (ms desde epoch).
  bool isValidAt(int atMs) {
    if (atMs < validFromMs) return false;
    if (validToMs != null && atMs > validToMs!) return false;
    return true;
  }

  /// Indica si el paquete está vencido respecto a [nowMs].
  bool isExpired(int nowMs) {
    if (validToMs == null) return false;
    return nowMs > validToMs!;
  }

  /// Clave legible para identificar la categoría tarifaria.
  String get categoryKey => '${operationBase}_$vehicleType';

  @override
  String toString() {
    return 'TariffPackage(id=$id, version=$version, category=$categoryKey, '
        'flagfall=$flagfallCents, perKm=$perKmCents, perHour=$perHourCents)';
  }
}

/// Política de redondeo de importes tarifarios.
///
/// Después del retiro de la moneda de ₡5 (01/07/2026, BCCR), ARESEP ajusta
/// las tarifas al múltiplo de ₡10 más cercano. El redondeo se aplica a partir
/// de los resultados tarifarios originales sin redondeo (Boletín 25-2026).
class RoundingPolicy {
  /// Modo de redondeo: 'nearest_10' (múltiplo de 10 más cercano).
  final String mode;

  /// Fecha desde la cual aplica esta política (ms desde epoch).
  final int effectiveFromMs;

  /// Moneda de menor denominación disponible, en CENTAVOS (₡10 = 1000).
  final int minDenominationCents;

  const RoundingPolicy({
    required this.mode,
    required this.effectiveFromMs,
    this.minDenominationCents = 1000,
  });

  /// Redondea [amountCents] según la política.
  ///
  /// Para modo 'nearest_10': redondea al múltiplo de 10 más cercano.
  /// Los valores exactamente a la mitad se redondean hacia arriba.
  int round(int amountCents) {
    if (mode != 'nearest_10') return amountCents;
    final minDenom = minDenominationCents;
    final remainder = amountCents % minDenom;
    if (remainder == 0) return amountCents;
    final half = minDenom ~/ 2;
    if (remainder >= half) {
      return amountCents + (minDenom - remainder);
    }
    return amountCents - remainder;
  }

  @override
  String toString() {
    return 'RoundingPolicy(mode=$mode, minDenomination=$minDenominationCents)';
  }
}

/// Paquetes tarifarios de referencia (RE-0139-IT-2026, vigente desde 27/10/2026).
///
/// Valores verificados en ARESEP oficial (09/12/2026).
/// Estos son datos de referencia; el paquete productivo debe cargarse desde
/// un archivo firmado y verificarse su checksum.
class ReferenceTariffPackages {
  /// Política de redondeo vigente desde 01/07/2026 (retiro de moneda ₡5).
  static const RoundingPolicy roundingPolicy10 = RoundingPolicy(
    mode: 'nearest_10',
    effectiveFromMs: 1_782_864_000_000, // 01/07/2026 00:00:00 UTC
    minDenominationCents: 1000, // ₡10 = 1000 centavos
  );

  /// Fecha de vigencia de RE-0139-IT-2026: 27/10/2026.
  static const int validFrom2026 = 1_793_059_200_000; // 27/10/2026 00:00:00 UTC

  /// Tarifa regular / sedán.
  static const TariffPackage regularSedan = TariffPackage(
    id: 'RE-0139-IT-2026-regular-sedan',
    version: '1.0',
    jurisdiction: 'Costa Rica',
    operationBase: 'regular',
    vehicleType: 'sedan',
    validFromMs: validFrom2026,
    authority: 'ARESEP',
    resolution: 'RE-0139-IT-2026',
    flagfallCents: 87000, // ₡870 = 87000 centavos
    perKmCents: 87000, // ₡870 por km adicional
    perHourCents: 363000, // ₡3630 por hora de demora
    frontierSpeedKph: 12.0,
    roundingPolicy: roundingPolicy10,
  );

  /// Tarifa regular / adaptado para personas con discapacidad.
  static const TariffPackage regularAdapted = TariffPackage(
    id: 'RE-0139-IT-2026-regular-adapted',
    version: '1.0',
    jurisdiction: 'Costa Rica',
    operationBase: 'regular',
    vehicleType: 'adapted',
    validFromMs: validFrom2026,
    authority: 'ARESEP',
    resolution: 'RE-0139-IT-2026',
    flagfallCents: 78000, // ₡780
    perKmCents: 78000,
    perHourCents: 388000, // ₡3880 por hora
    frontierSpeedKph: 12.0,
    roundingPolicy: roundingPolicy10,
  );

  /// Tarifa regular / rural.
  static const TariffPackage regularRural = TariffPackage(
    id: 'RE-0139-IT-2026-regular-rural',
    version: '1.0',
    jurisdiction: 'Costa Rica',
    operationBase: 'regular',
    vehicleType: 'rural',
    validFromMs: validFrom2026,
    authority: 'ARESEP',
    resolution: 'RE-0139-IT-2026',
    flagfallCents: 96000, // ₡960
    perKmCents: 96000,
    perHourCents: 392000, // ₡3920 por hora
    frontierSpeedKph: 12.0,
    roundingPolicy: roundingPolicy10,
  );

  /// Tarifa aeropuerto / sedán.
  static const TariffPackage airportSedan = TariffPackage(
    id: 'RE-0139-IT-2026-airport-sedan',
    version: '1.0',
    jurisdiction: 'Costa Rica',
    operationBase: 'airport',
    vehicleType: 'sedan',
    validFromMs: validFrom2026,
    authority: 'ARESEP',
    resolution: 'RE-0139-IT-2026',
    flagfallCents: 75000, // ₡750
    perKmCents: 75000,
    perHourCents: 381000, // ₡3810 por hora
    frontierSpeedKph: 12.0,
    roundingPolicy: roundingPolicy10,
  );

  /// Tarifa aeropuerto / microbús.
  static const TariffPackage airportMicrobus = TariffPackage(
    id: 'RE-0139-IT-2026-airport-microbus',
    version: '1.0',
    jurisdiction: 'Costa Rica',
    operationBase: 'airport',
    vehicleType: 'microbus',
    validFromMs: validFrom2026,
    authority: 'ARESEP',
    resolution: 'RE-0139-IT-2026',
    flagfallCents: 75000, // ₡750
    perKmCents: 75000,
    perHourCents: 406000, // ₡4060 por hora
    frontierSpeedKph: 12.0,
    roundingPolicy: roundingPolicy10,
  );

  /// Paquete DEMO (no oficial, para pruebas cuando no hay paquete legal validado).
  static const TariffPackage demo = TariffPackage(
    id: 'DEMO-0.0.0',
    version: '0.0.0',
    jurisdiction: 'Costa Rica',
    operationBase: 'regular',
    vehicleType: 'sedan',
    validFromMs: 0,
    authority: 'DEMO',
    resolution: 'DEMO',
    flagfallCents: 87000,
    perKmCents: 87000,
    perHourCents: 363000,
    frontierSpeedKph: 12.0,
    roundingPolicy: roundingPolicy10,
    currency: 'CRC',
    checksum: null,
    checksumVerified: false,
  );

  /// Lista de todos los paquetes de referencia.
  static List<TariffPackage> get all => [
        regularSedan,
        regularAdapted,
        regularRural,
        airportSedan,
        airportMicrobus
      ];

  /// Busca un paquete por categoría (operationBase_vehicleType).
  static TariffPackage? byCategory(String categoryKey) {
    try {
      return all.firstWhere((p) => p.categoryKey == categoryKey);
    } catch (_) {
      return null;
    }
  }
}
