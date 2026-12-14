/// Modelo de una muestra GPS cruda recibida del proveedor de ubicación.
///
/// Conserva toda la evidencia necesaria para explicar el cálculo de distancia
/// sin depender de UI, plugins ni mapas. Todos los campos son finales e inmutables
/// una vez creados.
class GpsSample {
  /// Número de secuencia dentro del viaje (empezando en 1).
  final int seq;

  /// Marca de tiempo del proveedor (UTC, milisegundos desde epoch).
  final int providerTimeMs;

  /// Marca de tiempo de recepción con reloj monotónico local (ms).
  final int receivedMonotonicMs;

  /// Latitud en grados decimales.
  final double latitude;

  /// Longitud en grados decimales.
  final double longitude;

  /// Precisión horizontal reportada en metros (puede ser null si el proveedor no la expone).
  final double? accuracyMeters;

  /// Velocidad del proveedor en m/s (puede ser null).
  final double? speedMps;

  /// Rumbo del proveedor en grados (puede ser null).
  final double? headingDeg;

  /// Proveedor de ubicación (ej. "gps", "network", "fused").
  final String? provider;

  /// Indica si el SO reportó la ubicación como simulada (mock).
  final bool isMocked;

  /// Decisión del motor sobre esta muestra.
  final SampleDecision decision;

  /// Código de motivo de la decisión.
  final String? reasonCode;

  /// Hash de la muestra anterior en la cadena (para integridad, Fase 6).
  final String? previousHash;

  /// Hash calculado de esta muestra (para integridad, Fase 6).
  final String? currentHash;

  const GpsSample({
    required this.seq,
    required this.providerTimeMs,
    required this.receivedMonotonicMs,
    required this.latitude,
    required this.longitude,
    this.accuracyMeters,
    this.speedMps,
    this.headingDeg,
    this.provider,
    this.isMocked = false,
    this.decision = SampleDecision.pending,
    this.reasonCode,
    this.previousHash,
    this.currentHash,
  });

  /// Crea una copia con campos actualizados.
  GpsSample copyWith({
    int? seq,
    SampleDecision? decision,
    String? reasonCode,
    String? previousHash,
    String? currentHash,
  }) {
    return GpsSample(
      seq: seq ?? this.seq,
      providerTimeMs: providerTimeMs,
      receivedMonotonicMs: receivedMonotonicMs,
      latitude: latitude,
      longitude: longitude,
      accuracyMeters: accuracyMeters,
      speedMps: speedMps,
      headingDeg: headingDeg,
      provider: provider,
      isMocked: isMocked,
      decision: decision ?? this.decision,
      reasonCode: reasonCode ?? this.reasonCode,
      previousHash: previousHash ?? this.previousHash,
      currentHash: currentHash ?? this.currentHash,
    );
  }

  @override
  String toString() {
    return 'GpsSample(seq=$seq, lat=$latitude, lon=$longitude, acc=$accuracyMeters, '
        'decision=$decision, reason=$reasonCode)';
  }
}

/// Decisión del motor GPS sobre una muestra.
enum SampleDecision {
  /// Muestra aceptada y acumulada en la distancia.
  accepted,

  /// Muestra rechazada (no se acumula).
  rejected,

  /// Muestra marcada como sospechosa (se acumula pero con alerta).
  suspicious,

  /// Muestra aún no evaluada.
  pending,
}

/// Resultado del cálculo de distancia para un conjunto de muestras.
class DistanceResult {
  /// Distancia acumulada en metros (solo segmentos aceptados).
  final double totalMeters;

  /// Número de muestras aceptadas.
  final int acceptedCount;

  /// Número de muestras rechazadas.
  final int rejectedCount;

  /// Número de muestras sospechosas.
  final int suspiciousCount;

  /// Códigos de motivo encontrados (ej. "low_accuracy", "impossible_jump").
  final Set<String> reasonCodes;

  /// Calidad general del GPS ("buena", "degradada", "no_disponible").
  final String gpsQuality;

  /// Indica si hubo vacíos largos no medidos.
  final bool hasLongGap;

  /// Muestras aceptadas (para dibujar el trazo y medir tiempo de demora).
  final List<GpsSample> acceptedSamples;

  const DistanceResult({
    required this.totalMeters,
    required this.acceptedCount,
    required this.rejectedCount,
    required this.suspiciousCount,
    required this.reasonCodes,
    required this.gpsQuality,
    required this.hasLongGap,
    this.acceptedSamples = const [],
  });
}

/// Puerto/interfaz del proveedor de ubicación.
///
/// La implementación nativa (Android/iOS) debe cumplir este contrato. El dominio
/// no importa Flutter ni plugins: se prueba con un proveedor falso inyectado.
abstract class LocationProvider {
  /// Solicita permiso de ubicación en primer plano.
  Future<bool> requestForegroundPermission();

  /// Solicita permiso de ubicación en segundo plano (solo durante viaje activo).
  Future<bool> requestBackgroundPermission();

  /// Verifica si el permiso de ubicación está concedido.
  Future<bool> hasLocationPermission();

  /// Verifica si los servicios de ubicación están habilitados.
  Future<bool> isLocationEnabled();

  /// Inicia la recepción de muestras de ubicación.
  /// [onSample] se invoca con cada muestra recibida.
  Future<void> startLocationUpdates(void Function(GpsSample) onSample);

  /// Detiene la recepción de muestras.
  Future<void> stopLocationUpdates();

  /// Última ubicación conocida (puede ser null).
  Future<GpsSample?> getLastKnownLocation();
}
