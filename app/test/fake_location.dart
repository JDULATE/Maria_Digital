import 'package:gps_engine/gps_engine.dart';

/// Proveedor falso para pruebas: emite muestras bajo demanda.
class FakeLocationProvider implements LocationProvider {
  bool enabled = true;
  bool granted = true;
  bool updating = false;
  int startCalls = 0;
  void Function(GpsSample)? _sink;

  @override
  Future<bool> requestForegroundPermission() async => granted;
  @override
  Future<bool> requestBackgroundPermission() async => false;
  @override
  Future<bool> hasLocationPermission() async => granted;
  @override
  Future<bool> isLocationEnabled() async => enabled;
  @override
  Future<void> startLocationUpdates(void Function(GpsSample) onSample) async {
    updating = true;
    startCalls++;
    _sink = onSample;
  }

  @override
  Future<void> stopLocationUpdates() async {
    updating = false;
    _sink = null;
  }

  @override
  Future<GpsSample?> getLastKnownLocation() async => null;

  int _seq = 0;
  void emit(double lat, double lon, int tMs,
      {double? acc = 5, double? speed, bool mocked = false}) {
    _sink?.call(GpsSample(
      seq: ++_seq,
      providerTimeMs: 1700000000000 + tMs,
      receivedMonotonicMs: tMs + 1,
      latitude: lat,
      longitude: lon,
      accuracyMeters: acc,
      speedMps: speed,
      isMocked: mocked,
    ));
  }
}
