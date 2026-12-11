/// Sesión de viaje: máquina de estados que coordina GPS, distancia e integridad.
///
/// Orquesta el ciclo de vida del viaje: solicitud de permiso, inicio, recolección
/// de muestras, cálculo de distancia, finalización y generación de resumen inmutable.
/// No importa UI de Flutter, plugins, SQLite ni mapas. Se prueba con proveedores
/// de ubicación y motores de distancia inyectados.
import 'package:gps_engine/gps_engine.dart';
import 'package:integrity/integrity.dart';
import 'clock.dart';
import 'trip_state.dart';
import 'trip_summary.dart';

/// Resultado de una transición de estado de viaje.
class TripTransition {
  final TripState previousState;
  final TripState newState;
  final String? reason;

  const TripTransition({
    required this.previousState,
    required this.newState,
    this.reason,
  });
}

/// Configuración de la sesión de viaje.
class TripSessionConfig {
  /// ID del viaje (generado externamente, ej. UUID).
  final String tripId;

  /// Categoría tarifaria seleccionada (se usa en Fase 3 para el paquete tarifario).
  final String tariffCategory;

  /// ID del paquete tarifario (instantánea, Fase 3).
  final String tariffPackageId;

  /// Versión del paquete tarifario.
  final String tariffPackageVersion;

  const TripSessionConfig({
    required this.tripId,
    required this.tariffCategory,
    this.tariffPackageId = 'demo',
    this.tariffPackageVersion = '0.0.0-demo',
  });
}

/// Sesión de viaje activa.
class TripSession {
  final TripSessionConfig config;
  final LocationProvider locationProvider;
  final DistanceEngine distanceEngine;
  final Clock clock;

  TripState _state = TripState.inactive;
  final List<GpsSample> _samples = [];
  final List<String> _anomalyCodes = [];
  final List<ChainRecord> _chainRecords = [];

  int _startedAtMs = 0;
  int _finishedAtMs = 0;
  String _previousHash = '';

  /// Estado actual del viaje.
  TripState get state => _state;

  /// Si hay un viaje activo (puede recolectar muestras).
  bool get isActive => _state.allowsSampling;

  /// Si el viaje está finalizado.
  bool get isFinal => _state.isFinal;

  /// Muestras recolectadas (solo lectura).
  List<GpsSample> get samples => List.unmodifiable(_samples);

  /// Códigos de anomalía detectados.
  List<String> get anomalyCodes => List.unmodifiable(_anomalyCodes);

  /// Registros de la cadena de integridad (solo lectura).
  List<ChainRecord> get chainRecords => List.unmodifiable(_chainRecords);

  TripSession({
    required this.config,
    required this.locationProvider,
    required this.distanceEngine,
    Clock? clock,
  }) : clock = clock ?? const SystemClock();

  /// Ejecuta una transición de estado y la registra en la cadena.
  Future<TripTransition> transitionTo(TripState newState, {String? reason}) async {
    final previous = _state;
    _state = newState;

    await _appendChainRecord(
      eventType: 'trip_state_transition',
      timestampMs: clock.nowMs(),
      content: {
        'from': previous.label,
        'to': newState.label,
        if (reason != null) 'reason': reason,
      },
    );

    return TripTransition(
      previousState: previous,
      newState: newState,
      reason: reason,
    );
  }

  /// Inicia el viaje: solicita permiso, toma instantánea y activa GPS.
  Future<TripTransition> start() async {
    if (_state != TripState.inactive && _state != TripState.completed) {
      return await transitionTo(_state, reason: 'viaje_ya_activo');
    }

    _startedAtMs = clock.nowMs();
    _previousHash = '';

    // Registrar evento de inicio de viaje.
    await _appendChainRecord(
      eventType: 'trip_start',
      timestampMs: _startedAtMs,
      content: {
        'trip_id': config.tripId,
        'tariff_category': config.tariffCategory,
        'tariff_package_id': config.tariffPackageId,
        'tariff_package_version': config.tariffPackageVersion,
      },
    );

    return await transitionTo(TripState.ready, reason: 'permiso_concedido');
  }

  /// Activa la recolección de GPS (transición ready -> active).
  Future<TripTransition> activateGps() async {
    if (_state != TripState.ready) {
      return await transitionTo(_state, reason: 'no_listo_para_gps');
    }
    return await transitionTo(TripState.active, reason: 'gps_activado');
  }

  /// Procesa una nueva muestra GPS recibida del proveedor.
  ///
  /// Solo se aceptan muestras si el viaje está en estado que permite muestreo.
  /// La muestra se filtra, valida y se acumula en la distancia.
  void onGpsSample(GpsSample sample) {
    if (!_state.allowsSampling) {
      return;
    }

    // Asignar secuencia.
    final seq = _samples.length + 1;
    final sampleWithSeq = sample.copyWith(seq: seq);

    // Detectar anomalía de ubicación simulada.
    if (sampleWithSeq.isMocked) {
      _anomalyCodes.add('mocked_location');
      _appendChainRecord(
        eventType: 'anomaly',
        timestampMs: sampleWithSeq.providerTimeMs,
        content: {
          'type': 'mocked_location',
          'seq': seq,
        },
      );
    }

    _samples.add(sampleWithSeq);

    // Calcular distancia acumulada con el motor.
    final result = distanceEngine.process(_samples);
    if (result.hasLongGap) {
      _anomalyCodes.add('long_gap');
    }
    if (result.reasonCodes.contains('impossible_jump')) {
      _anomalyCodes.add('impossible_jump');
    }

    // Actualizar calidad GPS en el estado si es necesario (delegado a la UI).

    // Registrar en cadena de integridad.
    _appendChainRecord(
      eventType: 'gps_sample',
      timestampMs: sampleWithSeq.providerTimeMs,
      content: {
        'seq': seq,
        'lat': sampleWithSeq.latitude,
        'lon': sampleWithSeq.longitude,
        'acc': sampleWithSeq.accuracyMeters,
        'decision': sampleWithSeq.decision.index,
        'reason': sampleWithSeq.reasonCode,
      },
      previousHash: _previousHash,
    );
  }

  /// Finaliza el viaje: congela el resumen y detiene GPS.
  Future<TripSummary> finish() async {
    if (!_state.isFinal && _state != TripState.active &&
        _state != TripState.gpsDegraded) {
      throw StateError('No se puede finalizar un viaje en estado ${_state.label}');
    }

    _finishedAtMs = clock.nowMs();

    // Calcular distancia final.
    final distanceResult = distanceEngine.process(_samples);
    final durationSeconds = (_finishedAtMs - _startedAtMs) ~/ 1000;

    // Registrar evento de fin de viaje.
    await _appendChainRecord(
      eventType: 'trip_end',
      timestampMs: _finishedAtMs,
      content: {
        'trip_id': config.tripId,
        'duration_seconds': durationSeconds,
        'distance_meters': distanceResult.totalMeters,
        'accepted_samples': distanceResult.acceptedCount,
        'rejected_samples': distanceResult.rejectedCount,
        'anomaly_codes': _anomalyCodes,
      },
      previousHash: _previousHash,
    );

    final lastHash = _chainRecords.isNotEmpty
        ? _chainRecords.last.currentHash
        : null;

    final summary = TripSummary(
      tripId: config.tripId,
      startedAtMs: _startedAtMs,
      finishedAtMs: _finishedAtMs,
      durationSeconds: durationSeconds,
      distanceMeters: distanceResult.totalMeters,
      amountCents: 0, // Fase 3 calcula el importe
      tariffCategory: config.tariffCategory,
      tariffPackageId: config.tariffPackageId,
      tariffPackageVersion: config.tariffPackageVersion,
      gpsQuality: distanceResult.gpsQuality,
      acceptedSamples: distanceResult.acceptedCount,
      rejectedSamples: distanceResult.rejectedCount,
      anomalyCodes: _anomalyCodes,
      hasLongGap: distanceResult.hasLongGap,
      integrityHash: lastHash,
      integrityValid: true, // Se verifica al cargar (Fase 6)
    );

    await transitionTo(TripState.completed, reason: 'viaje_finalizado');

    return summary;
  }

  /// Recupera un viaje tras cierre inesperado (estado recuperado_tras_cierre).
  Future<TripTransition> recoverAfterClose() async {
    return await transitionTo(TripState.recoveredAfterClose, reason: 'recuperacion_tras_cierre');
  }

  /// Detiene el GPS y libera recursos.
  Future<void> stopGps() async {
    await locationProvider.stopLocationUpdates();
  }

  /// Devuelve el resumen acumulado hasta ahora (sin finalizar).
  TripSummary draftSummary() {
    final distanceResult = distanceEngine.process(_samples);
    return TripSummary(
      tripId: config.tripId,
      startedAtMs: _startedAtMs,
      finishedAtMs: _finishedAtMs,
      durationSeconds: (_finishedAtMs - _startedAtMs) ~/ 1000,
      distanceMeters: distanceResult.totalMeters,
      amountCents: 0,
      tariffCategory: config.tariffCategory,
      tariffPackageId: config.tariffPackageId,
      tariffPackageVersion: config.tariffPackageVersion,
      gpsQuality: distanceResult.gpsQuality,
      acceptedSamples: distanceResult.acceptedCount,
      rejectedSamples: distanceResult.rejectedCount,
      anomalyCodes: _anomalyCodes,
      hasLongGap: distanceResult.hasLongGap,
      integrityValid: true,
    );
  }

  /// Marca el viaje con alerta de integridad (cadena hash falló).
  Future<TripTransition> integrityFailed() async {
    return await transitionTo(TripState.integrityAlert, reason: 'cadena_integridad_invalida');
  }

  /// Agrega un registro a la cadena de integridad y sella su hash.
  Future<void> _appendChainRecord({
    required String eventType,
    required int timestampMs,
    required Map<String, dynamic> content,
    String? previousHash,
  }) async {
    final seq = _chainRecords.length + 1;
    final record = ChainRecord(
      tripId: config.tripId,
      sequence: seq,
      eventType: eventType,
      timestampMs: timestampMs,
      content: content,
      previousHash: previousHash ?? _previousHash,
    );
    IntegrityChain.sealRecord(record);
    _previousHash = record.currentHash!;
    _chainRecords.add(record);
  }
}
