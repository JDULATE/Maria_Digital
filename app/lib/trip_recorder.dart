import 'dart:async';
import 'dart:math';

import 'package:fare_engine/fare_engine.dart';
import 'package:gps_engine/gps_engine.dart';
import 'package:trace_engine/trace_engine.dart';

/// Instantánea inmutable del viaje en curso.
class RecorderSnapshot {
  final double distanceMeters;
  final int elapsedSeconds;
  final int waitingSeconds;
  final String gpsQuality; // buena | degradada | no_disponible
  final int acceptedSamples;
  final int rejectedSamples;
  final bool hasLongGap;
  final Set<String> reasonCodes;
  final List<TracePoint> trace;

  /// Tramos (distancia, tiempo) para el medidor acumulativo.
  final List<FareSegment> fareSegments;

  const RecorderSnapshot({
    this.distanceMeters = 0,
    this.elapsedSeconds = 0,
    this.waitingSeconds = 0,
    this.gpsQuality = 'no_disponible',
    this.acceptedSamples = 0,
    this.rejectedSamples = 0,
    this.hasLongGap = false,
    this.reasonCodes = const {},
    this.trace = const [],
    this.fareSegments = const [],
  });
}

enum StartResult { ok, permissionDenied, locationDisabled }

/// Conecta un [LocationProvider] con el motor de distancia único.
/// Dominio puro: no importa Flutter; se prueba con un proveedor falso.
class TripRecorder {
  final LocationProvider provider;
  final DistanceEngine engine;
  final double frontierSpeedKph;
  final void Function(RecorderSnapshot) onUpdate;

  final List<GpsSample> _samples = [];
  final Stopwatch _clock = Stopwatch();
  Timer? _tick;
  bool _running = false;
  RecorderSnapshot _last = const RecorderSnapshot();

  TripRecorder({
    required this.provider,
    required this.frontierSpeedKph,
    required this.onUpdate,
    this.engine = const DistanceEngine(),
  });

  RecorderSnapshot get snapshot => _last;

  /// Todas las muestras crudas recibidas (para sellar la cadena de integridad).
  List<GpsSample> get samples => List.unmodifiable(_samples);
  bool get isRunning => _running;

  Future<StartResult> start() async {
    if (!await provider.isLocationEnabled()) {
      return StartResult.locationDisabled;
    }
    if (!await provider.requestForegroundPermission()) {
      return StartResult.permissionDenied;
    }
    _samples.clear();
    _clock
      ..reset()
      ..start();
    _running = true;
    await provider.startLocationUpdates(_samples.add);
    // Una sola actualización por segundo hacia la UI (sin animación continua).
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _publish());
    return StartResult.ok;
  }

  /// Detiene el GPS de inmediato y devuelve la instantánea final.
  Future<RecorderSnapshot> stop() async {
    _tick?.cancel();
    _tick = null;
    await provider.stopLocationUpdates();
    _clock.stop();
    _running = false;
    return _compute();
  }

  void _publish() => onUpdate(_last = _compute());

  RecorderSnapshot _compute() {
    final r = engine.process(List.of(_samples));
    final acc = r.acceptedSamples;
    return _last = RecorderSnapshot(
      distanceMeters: r.totalMeters,
      elapsedSeconds: _clock.elapsed.inSeconds,
      waitingSeconds: _waitingSeconds(_samples),
      gpsQuality: r.gpsQuality,
      acceptedSamples: r.acceptedCount,
      rejectedSamples: r.rejectedCount,
      hasLongGap: r.hasLongGap,
      reasonCodes: r.reasonCodes,
      fareSegments: _fareSegments(_samples),
      trace: [
        for (final s in acc)
          TracePoint(
              latitude: s.latitude,
              longitude: s.longitude,
              providerTimeMs: s.providerTimeMs),
      ],
    );
  }

  /// Tramos entre muestras consecutivas con precisión válida. Se omiten los
  /// saltos imposibles y los vacíos largos (no medidos, no se cobran).
  List<FareSegment> _fareSegments(List<GpsSample> raw) {
    final out = <FareSegment>[];
    GpsSample? prev;
    for (final b in raw) {
      if ((b.accuracyMeters ?? 0) > engine.config.maxAccuracyMeters) continue;
      final a = prev;
      prev = b;
      if (a == null) continue;
      final dt = b.providerTimeMs - a.providerTimeMs;
      if (dt <= 0 || dt > engine.config.longGapSeconds * 1000) continue;
      final m = _approxMeters(a, b);
      if (m / (dt / 1000) > engine.config.maxSpeedMps) continue;
      out.add(FareSegment(millimeters: (m * 1000).round(), milliseconds: dt));
    }
    return out;
  }

  /// Tiempo (s) con velocidad bajo la frontera tarifaria entre muestras
  /// aceptadas consecutivas. Los vacíos largos no se cuentan (no medidos).
  int _waitingSeconds(List<GpsSample> acc) {
    var ms = 0;
    for (var i = 1; i < acc.length; i++) {
      final a = acc[i - 1], b = acc[i];
      if ((b.accuracyMeters ?? 0) > engine.config.maxAccuracyMeters) continue;
      final dt = b.providerTimeMs - a.providerTimeMs;
      if (dt <= 0 || dt > engine.config.longGapSeconds * 1000) continue;
      final mps = b.speedMps ?? _approxMeters(a, b) / (dt / 1000);
      if (mps * 3.6 < frontierSpeedKph) ms += dt;
    }
    return ms ~/ 1000;
  }

  double _approxMeters(GpsSample a, GpsSample b) {
    const r = 6371000.0;
    final dLat = (b.latitude - a.latitude) * pi / 180;
    final dLon = (b.longitude - a.longitude) * pi / 180;
    final x = dLon * cos((a.latitude + b.latitude) / 2 * pi / 180);
    return r * sqrt(x * x + dLat * dLat);
  }
}
