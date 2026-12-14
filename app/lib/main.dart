import 'package:fare_engine/fare_engine.dart';
import 'package:gps_engine/gps_engine.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:trace_engine/trace_engine.dart';
import 'package:trip_export/trip_export.dart' show DriverProfile;
import 'package:trip_domain/trip_domain.dart';

import 'data/geolocator_provider.dart';
import 'data/local_store.dart';
import 'trip_integrity.dart';
import 'trip_recorder.dart';
import 'map/map_pack_store.dart';
import 'map/route_map.dart';
import 'route_canvas.dart';
import 'screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Almacenamiento 100 % local (SQLite). Sin red.
  final dir = await getApplicationDocumentsDirectory();
  final store = await SqliteStore.open(p.join(dir.path, 'maria_digital.db'));
  final mapStore = MapPackStore(Directory(p.join(dir.path, 'maps')));
  runApp(MariaDigitalApp(store: store, mapStore: mapStore));
}

class MariaDigitalApp extends StatelessWidget {
  /// Almacén local; si es null se usa uno en memoria (pruebas).
  final LocalStore? store;
  final LocationProvider? locationProvider;
  final MapPackStore? mapStore; // null = sin mapa (pruebas)
  const MariaDigitalApp(
      {super.key, this.store, this.locationProvider, this.mapStore});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'María Digital',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1A5F7A),
        useMaterial3: true,
      ),
      home: HomePage(
          store: store, locationProvider: locationProvider, mapStore: mapStore),
    );
  }
}

class HomePage extends StatefulWidget {
  final LocalStore? store;
  final LocationProvider? locationProvider;
  final MapPackStore? mapStore;
  const HomePage({super.key, this.store, this.locationProvider, this.mapStore});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final LocalStore _store = widget.store ?? InMemoryStore();

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final trips = await _store.loadTrips();
    final profile = await _store.loadProfile();
    String? style;
    if (widget.mapStore != null &&
        (await _store.getSetting('show_map')) == '1') {
      final packs = await widget.mapStore!.installed();
      if (packs.isNotEmpty)
        style = await widget.mapStore!.styleFor(packs.first);
    }
    if (!mounted) return;
    setState(() {
      _mapStyle = style;
      _history
        ..clear()
        ..addAll(trips);
      _profile = profile;
    });
  }

  TripState _tripState = TripState.inactive;
  int _amountCents =
      0; // importe en centavos de colon (punto fijo, nunca double)
  int _distanceMeters = 0;
  int _elapsedSeconds = 0;
  final List<TripSummary> _history = [];
  DriverProfile? _profile; // null = invitado
  String? _mapStyle; // null = lienzo simple
  TripRecorder? _recorder;
  String? _notice;
  late final LocationProvider _location =
      widget.locationProvider ?? GeolocatorProvider();
  final List<TracePoint> _trace = []; // muestras aceptadas (solo dibujo)
  String _gpsQuality = 'No disponible'; // buena / degradada / no disponible

  // Paquete tarifario por defecto (regular / sedán). Fase 5 permitirá elegir categoría.
  final TariffPackage _tariffPackage = ReferenceTariffPackages.regularSedan;
  final FareMeter _fareMeter = const FareMeter();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('María Digital'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Perfil local del conductor (opcional)',
            onPressed: () async {
              final p = await Navigator.of(context).push<DriverProfile?>(
                MaterialPageRoute(
                    builder: (_) => ProfilePage(initial: _profile)),
              );
              await _store.saveProfile(p);
              if (!mounted) return;
              setState(() => _profile = p);
            },
          ),
          if (widget.mapStore != null)
            IconButton(
              icon: const Icon(Icons.map_outlined),
              tooltip: 'Mapa offline (opcional)',
              onPressed: () async {
                await Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => MapSettingsPage(
                        store: _store, packs: widget.mapStore!)));
                await _loadSaved();
              },
            ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Historial y recibos',
            onPressed: () async {
              await Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => HistoryPage(store: _store)));
              await _loadSaved();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Etiqueta de prototipo / informativo (regla 10 de AGENTS.md)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.5)),
              ),
              child: const Text(
                'PROTOTIPO / INFORMATIVO — No sustituye el taxímetro oficial autorizado',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),

            if (_notice != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(_notice!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red)),
              ),
            // Estado de viaje
            Text(
              _tripState.label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _gpsQualityLabel(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),

            // Importe en grande
            Text(
              _formatMoney(_amountCents),
              style: const TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Distancia y tiempo
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _StatChip(
                    label: 'Distancia',
                    value: '${(_distanceMeters / 1000).toStringAsFixed(2)} km'),
                const SizedBox(width: 16),
                _StatChip(label: 'Tiempo', value: _formatTime(_elapsedSeconds)),
              ],
            ),
            const SizedBox(height: 28),

            // Lienzo del recorrido (MVP: lienzo simple, sin mapa base — Fase 4 lo completa)
            Expanded(
              child: _mapStyle != null
                  ? RouteMap(style: _mapStyle!, points: _trace)
                  : RouteCanvas(points: _trace),
            ),
            const SizedBox(height: 20),

            // Botón principal Iniciar / Finalizar
            FilledButton(
              onPressed: _tripState == TripState.inactive ||
                      _tripState == TripState.completed
                  ? _startTrip
                  : _tripState == TripState.active
                      ? _finishTrip
                      : null,
              child: Text(
                _tripState == TripState.active
                    ? 'Finalizar viaje'
                    : 'Iniciar viaje',
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => ComparisonPage(
                          lastTrip: _history.isEmpty ? null : _history.last)),
                );
              },
              child: const Text(
                'Comparar con otro recibo (datos introducidos manualmente)',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _gpsQualityLabel() {
    switch (_gpsQuality) {
      case 'buena':
        return 'Calidad GPS: buena';
      case 'degradada':
        return 'Calidad GPS: degradada';
      case 'mala':
        return 'Calidad GPS: mala';
      default:
        return 'Calidad GPS: no disponible';
    }
  }

  String _formatMoney(int cents) {
    final colones = cents ~/ 100;
    final centavos = cents % 100;
    return '₡$colones.${centavos.toString().padLeft(2, '0')}';
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _startTrip() async {
    setState(() {
      _tripState = TripState.requestingPermission;
      _trace.clear();
      _distanceMeters = 0;
      _elapsedSeconds = 0;
      _gpsQuality = 'no_disponible';
    });
    // El paquete tarifario queda fijado al iniciar el viaje (regla 7).
    _recorder = TripRecorder(
      provider: _location,
      frontierSpeedKph: _tariffPackage.frontierSpeedKph,
      onUpdate: _applySnapshot,
    );
    final result = await _recorder!.start();
    if (!mounted) return;
    if (result != StartResult.ok) {
      setState(() {
        _tripState = TripState.inactive;
        _notice = result == StartResult.permissionDenied
            ? 'Permiso de ubicación denegado. Sin GPS no se puede medir el viaje.'
            : 'El GPS del teléfono está apagado. Actívelo para iniciar el viaje.';
      });
      return;
    }
    setState(() {
      _notice = null;
      _tripState = TripState.active;
      _amountCents = _tariffPackage.flagfallCents; // banderazo al iniciar
    });
  }

  void _applySnapshot(RecorderSnapshot s) {
    if (!mounted || _tripState != TripState.active) return;
    setState(() {
      _distanceMeters = s.distanceMeters.round();
      _elapsedSeconds = s.elapsedSeconds;
      _gpsQuality = s.gpsQuality;
      _trace
        ..clear()
        ..addAll(s.trace);
      _amountCents = _fareMeter
          .calculate(
            package: _tariffPackage,
            segments: s.fareSegments,
            nowMs: DateTime.now().millisecondsSinceEpoch,
          )
          .roundedCents;
    });
  }

  Future<void> _finishTrip() async {
    setState(() => _tripState = TripState.finalizing);
    final rec = _recorder!;
    // Libera el GPS de inmediato al finalizar (ADR-0002).
    final s = await rec.stop();
    _recorder = null;
    final breakdown = _fareMeter.calculate(
      package: _tariffPackage,
      segments: s.fareSegments,
      nowMs: DateTime.now().millisecondsSinceEpoch,
    );
    final now = DateTime.now().millisecondsSinceEpoch;
    final tripId = 'T$now';
    final sealed = sealTrip(
      tripId: tripId,
      samples: rec.samples,
      endedAtMs: now,
      amountCents: breakdown.roundedCents,
      distanceMeters: s.distanceMeters,
    );
    final summary = TripSummary(
      tripId: tripId,
      startedAtMs: now - s.elapsedSeconds * 1000,
      finishedAtMs: now,
      durationSeconds: s.elapsedSeconds,
      distanceMeters: s.distanceMeters,
      amountCents: breakdown.roundedCents,
      tariffCategory: _profile?.tariffCategory ?? 'regular_sedan',
      tariffPackageId: _tariffPackage.id,
      tariffPackageVersion: _tariffPackage.version,
      gpsQuality: s.gpsQuality,
      acceptedSamples: s.acceptedSamples,
      rejectedSamples: s.rejectedSamples,
      // stopped_jitter es reposo normal, no una anomalía.
      anomalyCodes: (s.reasonCodes.toList()..sort())
          .where((c) => c != 'stopped_jitter')
          .toList(),
      hasLongGap: s.hasLongGap,
      integrityHash: sealed.lastHash,
      integrityValid: sealed.valid,
    );
    await _store.addTrip(summary);
    if (!mounted) return;
    setState(() {
      _tripState = TripState.completed;
      _amountCents = breakdown.roundedCents;
      _distanceMeters = s.distanceMeters.round();
      _elapsedSeconds = s.elapsedSeconds;
      _gpsQuality = s.gpsQuality;
      _history.add(summary);
    });
  }

  @override
  void dispose() {
    _recorder?.stop(); // nunca dejar el GPS abierto
    super.dispose();
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
