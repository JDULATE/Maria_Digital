import 'dart:math';

import 'gps_sample.dart';

/// Motor de distancia geodésica determinista.
///
/// Calcula distancia entre muestras GPS consecutivas usando la fórmula de
/// Haversine, aplica filtros de validación, suprime jitter con vehículo
/// detenido e histéresis, y detecta saltos físicamente imposibles.
///
/// Todo es determinista: mismas muestras → misma distancia. Se prueba con
/// muestras sintéticas sin necesidad de hardware GPS.
class DistanceEngine {
  /// Umbral de precisión horizontal máxima aceptada (metros).
  /// Muestras con precisión peor que este valor se rechazan.
  static const double maxAccuracyMeters = 50.0;

  /// Umbral de movimiento: distancia mínima (m) para considerar que el vehículo
  /// se movió entre dos muestras consecutivas.
  static const double movementThresholdMeters = 3.0;

  /// Histéresis para jitter con vehículo detenido (metros).
  /// Si el vehículo está detenido y la nueva muestra está dentro de este radio,
  /// se suprime el segmento (no se acumula distancia).
  static const double stoppedJitterRadiusMeters = 5.0;

  /// Velocidad máxima implícita aceptada (m/s) ≈ 180 km/h.
  static const double maxSpeedMps = 50.0;

  /// Tiempo máximo de vacío (segundos) antes de marcar el viaje como "no medido".
  static const int longGapSeconds = 120;

  /// Radio de la Tierra en metros.
  static const double _earthRadiusMeters = 6371000.0;

  /// Configuración opcional del motor.
  final DistanceEngineConfig config;

  const DistanceEngine({DistanceEngineConfig? config})
      : config = config ?? const DistanceEngineConfig();

  /// Procesa una lista ordenada de muestras y devuelve el resultado de distancia.
  DistanceResult process(List<GpsSample> samples) {
    if (samples.isEmpty) {
      return const DistanceResult(
        totalMeters: 0.0,
        acceptedCount: 0,
        rejectedCount: 0,
        suspiciousCount: 0,
        reasonCodes: {},
        gpsQuality: 'no_disponible',
        hasLongGap: false,
      );
    }

    final accepted = <GpsSample>[];
    final reasonCodes = <String>{};
    int rejectedCount = 0;
    int suspiciousCount = 0;

    // Validar rangos de coordenadas y marcas de tiempo (paso 1 del algoritmo).
    final validSamples = <GpsSample>[];
    for (final sample in samples) {
      final validation = _validateSample(sample);
      if (!validation.isValid) {
        rejectedCount++;
        reasonCodes.addAll(validation.reasonCodes);
        continue;
      }
      validSamples.add(sample);
    }

    // Rechazar duplicados y muestras fuera de orden (paso 2).
    final orderedSamples = _removeDuplicatesAndOutOfOrder(validSamples);
    rejectedCount += validSamples.length - orderedSamples.length;

    // Procesar segmentos consecutivos (pasos 3-9).
    GpsSample? lastAccepted;
    int? lastSeenMs; // última muestra con precisión válida (aceptada o no)
    int jitterCount = 0; // reposo normal: no es un fallo del GPS
    bool vehicleStopped = false;
    bool hasLongGap = false;

    for (int i = 0; i < orderedSamples.length; i++) {
      final current = orderedSamples[i];

      // Evaluar precisión horizontal (paso 4).
      if (current.accuracyMeters != null &&
          current.accuracyMeters! > config.maxAccuracyMeters) {
        rejectedCount++;
        reasonCodes.add('low_accuracy');
        continue;
      }

      // Si hay muestra previa aceptada, calcular segmento.
      if (lastAccepted != null) {
        final segment = _evaluateSegment(lastAccepted, current, vehicleStopped);
        vehicleStopped = segment.vehicleStopped;

        // Vacío largo respecto a la última muestra aceptada (paso 9). Se mide
        // ANTES de actualizar lastAccepted.
        final gapSeconds = (current.providerTimeMs - lastSeenMs!) ~/ 1000;
        if (gapSeconds > config.longGapSeconds) {
          hasLongGap = true;
          reasonCodes.add('long_gap');
        }

        switch (segment.decision) {
          case SampleDecision.accepted:
            accepted.add(current);
            lastAccepted = current;
            break;
          case SampleDecision.rejected:
            if (segment.reasonCodes.contains('stopped_jitter')) {
              jitterCount++;
            } else {
              rejectedCount++;
            }
            reasonCodes.addAll(segment.reasonCodes);
            break;
          case SampleDecision.suspicious:
            suspiciousCount++;
            reasonCodes.addAll(segment.reasonCodes);
            accepted.add(current);
            lastAccepted = current;
            break;
          case SampleDecision.pending:
            // No debería ocurrir aquí.
            break;
        }
      } else {
        // Primera muestra válida.
        accepted.add(current);
        lastAccepted = current;
      }
      lastSeenMs = current.providerTimeMs;
    }

    final totalMeters = _accumulateDistance(accepted);
    final gpsQuality = _evaluateGpsQuality(
      accepted.length,
      rejectedCount,
      suspiciousCount,
      samples.length - jitterCount,
    );

    return DistanceResult(
      totalMeters: totalMeters,
      acceptedCount: accepted.length,
      rejectedCount: rejectedCount,
      suspiciousCount: suspiciousCount,
      reasonCodes: reasonCodes,
      gpsQuality: gpsQuality,
      hasLongGap: hasLongGap,
      acceptedSamples: List.unmodifiable(accepted),
    );
  }

  /// Valida rangos de coordenadas y marcas de tiempo de una muestra individual.
  _SampleValidation _validateSample(GpsSample sample) {
    final reasons = <String>{};

    if (sample.latitude < -90 || sample.latitude > 90) {
      reasons.add('invalid_latitude');
    }
    if (sample.longitude < -180 || sample.longitude > 180) {
      reasons.add('invalid_longitude');
    }
    if (sample.providerTimeMs <= 0) {
      reasons.add('invalid_timestamp');
    }
    if (sample.receivedMonotonicMs <= 0) {
      reasons.add('invalid_received_time');
    }
    if (sample.isMocked) {
      reasons.add('mocked_location');
    }

    return _SampleValidation(
      isValid: reasons.isEmpty,
      reasonCodes: reasons,
    );
  }

  /// Elimina duplicados (mismas coordenadas y tiempo) y muestras fuera de orden.
  List<GpsSample> _removeDuplicatesAndOutOfOrder(List<GpsSample> samples) {
    final result = <GpsSample>[];
    int lastTime = -1;

    for (final sample in samples) {
      // Fuera de orden: tiempo menor o igual al anterior.
      if (sample.providerTimeMs <= lastTime) {
        continue;
      }
      // Mismas coordenadas con tiempo posterior NO es duplicado: es un
      // vehículo detenido (el jitter lo trata el paso 7).
      result.add(sample);
      lastTime = sample.providerTimeMs;
    }

    return result;
  }

  /// Evalúa un segmento entre dos muestras consecutivas.
  _SegmentEvaluation _evaluateSegment(
    GpsSample previous,
    GpsSample current,
    bool vehicleStopped,
  ) {
    final reasonCodes = <String>{};
    var decision = SampleDecision.accepted;
    var newVehicleStopped = vehicleStopped;

    // Calcular distancia geodésica (Haversine) (paso 4 del algoritmo general).
    final distanceM = _haversine(
      previous.latitude,
      previous.longitude,
      current.latitude,
      current.longitude,
    );

    // Calcular tiempo transcurrido.
    final deltaSeconds =
        (current.providerTimeMs - previous.providerTimeMs) / 1000.0;

    // Suprimir jitter con vehículo detenido (paso 7).
    if (vehicleStopped && distanceM <= config.stoppedJitterRadiusMeters) {
      return _SegmentEvaluation(
        decision: SampleDecision.rejected,
        reasonCodes: {'stopped_jitter'},
        vehicleStopped: true,
        distanceMeters: 0.0,
      );
    }

    // Detectar salto físicamente imposible (paso 6).
    if (deltaSeconds > 0) {
      final impliedSpeed = distanceM / deltaSeconds;
      if (impliedSpeed > config.maxSpeedMps) {
        return _SegmentEvaluation(
          decision: SampleDecision.rejected,
          reasonCodes: {'impossible_jump'},
          vehicleStopped: false,
          distanceMeters: 0.0,
        );
      }
    }

    // Detectar baja precisión en el extremo del segmento.
    if (current.accuracyMeters != null &&
        current.accuracyMeters! > config.maxAccuracyMeters * 1.5) {
      decision = SampleDecision.suspicious;
      reasonCodes.add('borderline_accuracy');
    }

    // Determinar si el vehículo está detenido para jitter futuro.
    if (distanceM <= config.movementThresholdMeters) {
      newVehicleStopped = true;
    } else {
      newVehicleStopped = false;
    }

    // Acumular solo segmentos aceptados (paso 8): si distancia es muy pequeña
    // pero no es jitter detenido, aún así se acepta (ruido menor).
    return _SegmentEvaluation(
      decision: decision,
      reasonCodes: reasonCodes,
      vehicleStopped: newVehicleStopped,
      distanceMeters: distanceM,
    );
  }

  /// Acumula la distancia de las muestras aceptadas.
  double _accumulateDistance(List<GpsSample> accepted) {
    double total = 0.0;
    for (int i = 1; i < accepted.length; i++) {
      total += _haversine(
        accepted[i - 1].latitude,
        accepted[i - 1].longitude,
        accepted[i].latitude,
        accepted[i].longitude,
      );
    }
    return total;
  }

  /// Fórmula de Haversine para distancia geodésica entre dos puntos.
  double _haversine(double lat1, double lon1, double lat2, double lon2) {
    final lat1Rad = _degreesToRadians(lat1);
    final lat2Rad = _degreesToRadians(lat2);
    final deltaLat = _degreesToRadians(lat2 - lat1);
    final deltaLon = _degreesToRadians(lon2 - lon1);

    final a = sin(deltaLat / 2) * sin(deltaLat / 2) +
        (cos(lat1Rad) * cos(lat2Rad) * sin(deltaLon / 2) * sin(deltaLon / 2));
    final c = 2 * asin(sqrt(a));

    return _earthRadiusMeters * c;
  }

  double _degreesToRadians(double degrees) =>
      degrees * 3.141592653589793 / 180.0;

  /// Evalúa la calidad general del GPS basada en conteos.
  String _evaluateGpsQuality(
      int accepted, int rejected, int suspicious, int total) {
    if (total == 0) return 'no_disponible';
    final rejectedRatio = (rejected + suspicious) / total;
    if (rejectedRatio > 0.5) return 'no_disponible';
    if (rejectedRatio > 0.2) return 'degradada';
    return 'buena';
  }
}

/// Configuración del motor de distancia.
class DistanceEngineConfig {
  final double maxAccuracyMeters;
  final double movementThresholdMeters;
  final double stoppedJitterRadiusMeters;
  final double maxSpeedMps;
  final int longGapSeconds;

  const DistanceEngineConfig({
    this.maxAccuracyMeters = DistanceEngine.maxAccuracyMeters,
    this.movementThresholdMeters = DistanceEngine.movementThresholdMeters,
    this.stoppedJitterRadiusMeters = DistanceEngine.stoppedJitterRadiusMeters,
    this.maxSpeedMps = DistanceEngine.maxSpeedMps,
    this.longGapSeconds = DistanceEngine.longGapSeconds,
  });
}

class _SampleValidation {
  final bool isValid;
  final Set<String> reasonCodes;

  const _SampleValidation({required this.isValid, required this.reasonCodes});
}

class _SegmentEvaluation {
  final SampleDecision decision;
  final Set<String> reasonCodes;
  final bool vehicleStopped;
  final double distanceMeters;

  const _SegmentEvaluation({
    required this.decision,
    required this.reasonCodes,
    required this.vehicleStopped,
    required this.distanceMeters,
  });
}
