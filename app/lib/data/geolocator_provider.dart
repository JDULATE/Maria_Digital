import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:gps_engine/gps_engine.dart';

/// Implementación de [LocationProvider] sobre `geolocator` (ADR-0009).
///
/// Solo pide ubicación mientras hay un viaje activo: no existe ningún stream
/// abierto fuera de [startLocationUpdates]/[stopLocationUpdates]. No usa red.
class GeolocatorProvider implements LocationProvider {
  StreamSubscription<Position>? _sub;
  final Stopwatch _mono = Stopwatch()..start();
  int _seq = 0;

  @override
  Future<bool> requestForegroundPermission() async {
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) {
      p = await Geolocator.requestPermission();
    }
    return p == LocationPermission.whileInUse || p == LocationPermission.always;
  }

  /// No se solicita permiso "siempre": el servicio en primer plano de Android
  /// con notificación visible basta mientras el viaje está activo.
  @override
  Future<bool> requestBackgroundPermission() async => false;

  @override
  Future<bool> hasLocationPermission() async {
    final p = await Geolocator.checkPermission();
    return p == LocationPermission.whileInUse || p == LocationPermission.always;
  }

  @override
  Future<bool> isLocationEnabled() => Geolocator.isLocationServiceEnabled();

  @override
  Future<void> startLocationUpdates(void Function(GpsSample) onSample) async {
    await stopLocationUpdates();
    _seq = 0;
    _sub = Geolocator.getPositionStream(
      locationSettings: AndroidSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 0,
        intervalDuration: const Duration(seconds: 1),
        // Servicio en primer plano con notificación persistente (ADR-0002).
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationTitle: 'María Digital — viaje en curso',
          notificationText: 'Midiendo el viaje con GPS (sin Internet).',
          enableWakeLock: false,
        ),
      ),
    ).listen((p) {
      onSample(GpsSample(
        seq: ++_seq,
        providerTimeMs: p.timestamp.millisecondsSinceEpoch,
        receivedMonotonicMs: _mono.elapsedMilliseconds + 1,
        latitude: p.latitude,
        longitude: p.longitude,
        accuracyMeters: p.accuracy,
        speedMps: p.speed >= 0 ? p.speed : null,
        headingDeg: p.heading >= 0 ? p.heading : null,
        provider: 'geolocator',
        isMocked: p.isMocked,
      ));
    });
  }

  @override
  Future<void> stopLocationUpdates() async {
    await _sub?.cancel();
    _sub = null;
  }

  @override
  Future<GpsSample?> getLastKnownLocation() async => null;
}
