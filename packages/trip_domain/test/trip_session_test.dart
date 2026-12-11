import 'package:gps_engine/gps_engine.dart';
import 'package:trip_domain/trip_domain.dart';
import 'package:test/test.dart';

/// Proveedor de ubicación falso para pruebas.
class FakeLocationProvider extends LocationProvider {
  bool permissionGranted = false;
  bool locationEnabled = true;
  final List<GpsSample> emittedSamples = <GpsSample>[];
  void Function(GpsSample)? onSampleCallback;
  bool updatesStarted = false;
  bool updatesStopped = false;

  @override
  Future<bool> requestForegroundPermission() async {
    permissionGranted = true;
    return true;
  }

  @override
  Future<bool> requestBackgroundPermission() async {
    permissionGranted = true;
    return true;
  }

  @override
  Future<bool> hasLocationPermission() async => permissionGranted;

  @override
  Future<bool> isLocationEnabled() async => locationEnabled;

  @override
  Future<void> startLocationUpdates(void Function(GpsSample) onSample) async {
    updatesStarted = true;
    onSampleCallback = onSample;
  }

  @override
  Future<void> stopLocationUpdates() async {
    updatesStopped = true;
  }

  @override
  Future<GpsSample?> getLastKnownLocation() async => null;

  /// Simula que el proveedor entrega una muestra.
  void emitSample(GpsSample sample) {
    onSampleCallback?.call(sample);
    emittedSamples.add(sample);
  }
}

void main() {
  group('TripSession - máquina de estados', () {
    test('estado inicial es inactivo', () {
      final provider = FakeLocationProvider();
      final session = TripSession(
        config: const TripSessionConfig(
          tripId: 'trip-1',
          tariffCategory: 'regular_sedan',
        ),
        locationProvider: provider,
        distanceEngine: DistanceEngine(),
      );

      expect(session.state, equals(TripState.inactive));
      expect(session.isActive, isFalse);
      expect(session.isFinal, isFalse);
    });

    test('start() transiciona a ready', () async {
      final provider = FakeLocationProvider();
      final session = TripSession(
        config: const TripSessionConfig(
          tripId: 'trip-1',
          tariffCategory: 'regular_sedan',
        ),
        locationProvider: provider,
        distanceEngine: DistanceEngine(),
      );

      final transition = await session.start();

      expect(transition.newState, equals(TripState.ready));
      expect(session.state, equals(TripState.ready));
      expect(transition.previousState, equals(TripState.inactive));
    });

    test('activarGps() desde ready va a active', () async {
      final provider = FakeLocationProvider();
      final session = TripSession(
        config: const TripSessionConfig(
          tripId: 'trip-1',
          tariffCategory: 'regular_sedan',
        ),
        locationProvider: provider,
        distanceEngine: DistanceEngine(),
      );

      await session.start();
      final transition = await session.activateGps();

      expect(transition.newState, equals(TripState.active));
      expect(session.isActive, isTrue);
    });

    test('no se aceptan muestras si el viaje no está activo', () {
      final provider = FakeLocationProvider();
      final session = TripSession(
        config: const TripSessionConfig(
          tripId: 'trip-1',
          tariffCategory: 'regular_sedan',
        ),
        locationProvider: provider,
        distanceEngine: DistanceEngine(),
      );

      final sample = GpsSample(
        seq: 1,
        providerTimeMs: 1000,
        receivedMonotonicMs: 1000,
        latitude: 9.9329,
        longitude: -84.0829,
        accuracyMeters: 5.0,
      );

      session.onGpsSample(sample);

      expect(session.samples, isEmpty);
    });

    test('se aceptan muestras cuando el viaje está activo', () async {
      final provider = FakeLocationProvider();
      final session = TripSession(
        config: const TripSessionConfig(
          tripId: 'trip-1',
          tariffCategory: 'regular_sedan',
        ),
        locationProvider: provider,
        distanceEngine: DistanceEngine(),
      );

      await session.start();
      await session.activateGps();

      final sample = GpsSample(
        seq: 1,
        providerTimeMs: 1000,
        receivedMonotonicMs: 1000,
        latitude: 9.9329,
        longitude: -84.0829,
        accuracyMeters: 5.0,
      );
      session.onGpsSample(sample);

      expect(session.samples, hasLength(1));
      expect(session.chainRecords, isNotEmpty);
    });

    test('finish() genera resumen y transiciona a completed', () async {
      final provider = FakeLocationProvider();
      final session = TripSession(
        config: const TripSessionConfig(
          tripId: 'trip-1',
          tariffCategory: 'regular_sedan',
        ),
        locationProvider: provider,
        distanceEngine: DistanceEngine(),
      );

      await session.start();
      await session.activateGps();

      // Agregar dos muestras con distancia conocida
      session.onGpsSample(GpsSample(
        seq: 1,
        providerTimeMs: 1000,
        receivedMonotonicMs: 1000,
        latitude: 9.9329,
        longitude: -84.0829,
        accuracyMeters: 5.0,
      ));
      session.onGpsSample(GpsSample(
        seq: 2,
        providerTimeMs: 2000,
        receivedMonotonicMs: 2000,
        latitude: 9.9330,
        longitude: -84.0829,
        accuracyMeters: 5.0,
      ));

      final summary = await session.finish();

      expect(session.state, equals(TripState.completed));
      expect(session.isFinal, isTrue);
      expect(summary.tripId, equals('trip-1'));
      expect(summary.distanceMeters, greaterThan(0));
      expect(summary.acceptedSamples, equals(2));
      expect(summary.integrityValid, isTrue);
    });

    test('finish() sin start() lanza error', () async {
      final provider = FakeLocationProvider();
      final session = TripSession(
        config: const TripSessionConfig(
          tripId: 'trip-1',
          tariffCategory: 'regular_sedan',
        ),
        locationProvider: provider,
        distanceEngine: DistanceEngine(),
      );

      expect(() => session.finish(), throwsA(isA<StateError>()));
    });

    test('integrityFailed() transiciona a integrityAlert', () async {
      final provider = FakeLocationProvider();
      final session = TripSession(
        config: const TripSessionConfig(
          tripId: 'trip-1',
          tariffCategory: 'regular_sedan',
        ),
        locationProvider: provider,
        distanceEngine: DistanceEngine(),
      );

      await session.integrityFailed();

      expect(session.state, equals(TripState.integrityAlert));
      expect(session.state.isFinal, isTrue);
    });
  });

  group('TripSession - detección de anomalías', () {
    test('ubicación simulada se registra como anomalía', () async {
      final provider = FakeLocationProvider();
      final session = TripSession(
        config: const TripSessionConfig(
          tripId: 'trip-1',
          tariffCategory: 'regular_sedan',
        ),
        locationProvider: provider,
        distanceEngine: DistanceEngine(),
      );

      await session.start();
      await session.activateGps();

      final mockedSample = GpsSample(
        seq: 1,
        providerTimeMs: 1000,
        receivedMonotonicMs: 1000,
        latitude: 9.9329,
        longitude: -84.0829,
        accuracyMeters: 5.0,
        isMocked: true,
      );
      session.onGpsSample(mockedSample);

      expect(session.anomalyCodes, contains('mocked_location'));
    });
  });

  group('TripSession - determinismo', () {
    test('mismo flujo produce misma cadena de integridad', () async {
      final clock = FakeClock(1_000_000);

      final session1 = TripSession(
        config: const TripSessionConfig(
          tripId: 'trip-1',
          tariffCategory: 'regular_sedan',
        ),
        locationProvider: FakeLocationProvider(),
        distanceEngine: DistanceEngine(),
        clock: clock,
      );
      final session2 = TripSession(
        config: const TripSessionConfig(
          tripId: 'trip-1',
          tariffCategory: 'regular_sedan',
        ),
        locationProvider: FakeLocationProvider(),
        distanceEngine: DistanceEngine(),
        clock: FakeClock(1_000_000),
      );

      await session1.start();
      await session1.activateGps();
      session1.onGpsSample(GpsSample(
        seq: 1,
        providerTimeMs: 1000,
        receivedMonotonicMs: 1000,
        latitude: 9.9329,
        longitude: -84.0829,
        accuracyMeters: 5.0,
      ));
      final s1 = await session1.finish();

      await session2.start();
      await session2.activateGps();
      session2.onGpsSample(GpsSample(
        seq: 1,
        providerTimeMs: 1000,
        receivedMonotonicMs: 1000,
        latitude: 9.9329,
        longitude: -84.0829,
        accuracyMeters: 5.0,
      ));
      final s2 = await session2.finish();

      // La cadena debe ser la misma (mismo tripId, mismos eventos, mismo orden, mismo reloj)
      expect(s1.integrityHash, equals(s2.integrityHash));
      expect(s1.distanceMeters, equals(s2.distanceMeters));
    });
  });
}
