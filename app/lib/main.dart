import 'package:fare_engine/fare_engine.dart';
import 'package:flutter/material.dart';
import 'package:trip_domain/trip_domain.dart';

void main() {
  runApp(const MariaDigitalApp());
}

class MariaDigitalApp extends StatelessWidget {
  const MariaDigitalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'María Digital',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1A5F7A),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  TripState _tripState = TripState.inactive;
  int _amountCents = 0; // importe en centavos de colon (punto fijo, nunca double)
  int _distanceMeters = 0;
  int _elapsedSeconds = 0;
  int _waitingSeconds = 0;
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
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              );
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
                _StatChip(label: 'Distancia', value: '${_distanceMeters / 1000} km'),
                const SizedBox(width: 16),
                _StatChip(label: 'Tiempo', value: _formatTime(_elapsedSeconds)),
              ],
            ),
            const SizedBox(height: 28),

            // Lienzo del recorrido (MVP: lienzo simple, sin mapa base — Fase 4 lo completa)
            Expanded(
              child: _RouteCanvas(
                samples: const [],
                currentLocation: null,
              ),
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
                _tripState == TripState.active ? 'Finalizar viaje' : 'Iniciar viaje',
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ComparisonPage()),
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
      _amountCents = _tariffPackage.flagfallCents; // banderazo aplicado al iniciar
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

/// Pantalla de perfil local del conductor (opcional, uso invitado por defecto).
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil del conductor (local, opcional)'),
      ),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Perfil local opcional',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Text(
              'El uso invitado está activo por defecto. Este perfil es local y opcional; '
              'solo organiza identidad, vehículo e historial del conductor. No hay '
              'cuenta en la nube ni login remoto.',
            ),
          ],
        ),
      ),
    );
  }
}

/// Pantalla de comparación manual (Fase 5 completa la lógica). Fase 1 solo la esqueleto.
class ComparisonPage extends StatelessWidget {
  const ComparisonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Comparación manual'),
      ),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Comparar dos mediciones',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Text(
              'Cada persona mide en su propio teléfono. Aquí se ingresan la distancia '
              'y el monto del recibo de la otra persona como datos introducidos '
              'manualmente. Nunca modifican ningún viaje propio. Una discrepancia no '
              'es prueba de fraude.',
            ),
          ],
        ),
      ),
    );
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
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

/// Lienzo simple del recorrido (MVP, sin mapa base).
/// Fase 4 dibuja la polyline de muestras aceptadas y la posición actual.
class _RouteCanvas extends StatelessWidget {
  final List<Object> samples;
  final Object? currentLocation;
  const _RouteCanvas({required this.samples, this.currentLocation});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Text(
          'Recorrido (lienzo simple, sin mapa base)\n'
          'Se dibuja en Fase 4 con CustomPainter',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: 14),
        ),
      ),
    );
  }
}
