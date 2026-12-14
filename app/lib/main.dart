import 'package:fare_engine/fare_engine.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:trace_engine/trace_engine.dart';
import 'package:trip_export/trip_export.dart' show DriverProfile;
import 'package:trip_domain/trip_domain.dart';

import 'data/local_store.dart';
import 'route_canvas.dart';
import 'screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Almacenamiento 100 % local (SQLite). Sin red.
  final dir = await getApplicationDocumentsDirectory();
  final store = await SqliteStore.open(p.join(dir.path, 'maria_digital.db'));
  runApp(MariaDigitalApp(store: store));
}

class MariaDigitalApp extends StatelessWidget {
  /// Almacén local; si es null se usa uno en memoria (pruebas).
  final LocalStore? store;
  const MariaDigitalApp({super.key, this.store});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'María Digital',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1A5F7A),
        useMaterial3: true,
      ),
      home: HomePage(store: store),
    );
  }
}

class HomePage extends StatefulWidget {
  final LocalStore? store;
  const HomePage({super.key, this.store});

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
    if (!mounted) return;
    setState(() {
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
  int _waitingSeconds = 0;
  final List<TripSummary> _history = [];
  DriverProfile? _profile; // null = invitado
  final List<TracePoint> _trace = []; // muestras aceptadas (solo dibujo)
  String _gpsQuality = 'No disponible'; // buena / degradada / no disponible

  // Paquete tarifario por defecto (regular / sedán). Fase 5 permitirá elegir categoría.
  final TariffPackage _tariffPackage = ReferenceTariffPackages.regularSedan;
  final FareEngine _fareEngine = FareEngine();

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
                    label: 'Distancia', value: '${_distanceMeters / 1000} km'),
                const SizedBox(width: 16),
                _StatChip(label: 'Tiempo', value: _formatTime(_elapsedSeconds)),
              ],
            ),
            const SizedBox(height: 28),

            // Lienzo del recorrido (MVP: lienzo simple, sin mapa base — Fase 4 lo completa)
            Expanded(
              child: RouteCanvas(points: _trace),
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
    });
    // Fase 2 implementa el flujo de permisos y motor GPS real.
    // Por ahora simulamos la transición a activo con tarifa por defecto.
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() {
      _tripState = TripState.active;
      _gpsQuality = 'buena';
      _amountCents =
          _tariffPackage.flagfallCents; // banderazo aplicado al iniciar
    });
  }

  Future<void> _finishTrip() async {
    setState(() {
      _tripState = TripState.finalizing;
    });

    // Calcular importe con el motor tarifario (Fase 3)
    final breakdown = _fareEngine.breakdown(
      package: _tariffPackage,
      distanceMeters: _distanceMeters,
      durationSeconds: _elapsedSeconds,
      waitingSeconds: _waitingSeconds,
      nowMs: DateTime.now().millisecondsSinceEpoch,
    );

    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() {
      _tripState = TripState.completed;
      _amountCents = breakdown.roundedCents;
      final now = DateTime.now().millisecondsSinceEpoch;
      final summary = TripSummary(
        tripId: 'T$now',
        startedAtMs: now - _elapsedSeconds * 1000,
        finishedAtMs: now,
        durationSeconds: _elapsedSeconds,
        distanceMeters: _distanceMeters.toDouble(),
        amountCents: breakdown.roundedCents,
        tariffCategory: _profile?.tariffCategory ?? 'regular_sedan',
        tariffPackageId: _tariffPackage.id,
        tariffPackageVersion: _tariffPackage.version,
        gpsQuality: _gpsQuality,
        acceptedSamples: _trace.length,
        rejectedSamples: 0,
        anomalyCodes: const [],
        hasLongGap: false,
        integrityValid: true,
      );
      _history.add(summary);
      _store.addTrip(summary);
    });
  }

  /// Simula avance del viaje (distancia y tiempo) para pruebas manuales.
  /// Fase 2 conectará esto con el motor GPS real.
  void simulateAdvance(int meters, int seconds, int waitingSeconds) {
    if (_tripState != TripState.active) return;
    setState(() {
      _distanceMeters += meters;
      _elapsedSeconds += seconds;
      _waitingSeconds += waitingSeconds;
      // Recalcular importe sobre la marcha con el motor tarifario
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final b = _fareEngine.breakdown(
        package: _tariffPackage,
        distanceMeters: _distanceMeters,
        durationSeconds: _elapsedSeconds,
        waitingSeconds: _waitingSeconds,
        nowMs: nowMs,
      );
      _amountCents = b.roundedCents;
      _gpsQuality = 'buena';
    });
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
