import 'package:comparison_engine/comparison_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/local_store.dart';
import 'package:trip_domain/trip_domain.dart';
import 'package:trip_export/trip_export.dart';

/// Perfil local opcional (invitado por defecto). Solo en memoria de sesión:
/// la persistencia SQLite queda pendiente (ADR-0003) y requiere pruebas de migración.
class ProfilePage extends StatefulWidget {
  final DriverProfile? initial;
  const ProfilePage({super.key, this.initial});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController _name =
      TextEditingController(text: widget.initial?.name ?? '');
  late final TextEditingController _plate =
      TextEditingController(text: widget.initial?.plate ?? '');
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _plate.dispose();
    super.dispose();
  }

  void _save() {
    try {
      final p = DriverProfile(
        name: _name.text.trim().isEmpty ? null : _name.text.trim(),
        plate: _plate.text.trim().isEmpty
            ? null
            : _plate.text.trim().toUpperCase(),
        tariffCategory: 'regular_sedan',
      );
      Navigator.of(context).pop<DriverProfile?>(p);
    } on ArgumentError catch (e) {
      setState(() => _error = e.message.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: const Text('Perfil del conductor (local, opcional)')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'El uso invitado está activo por defecto. Este perfil es local y opcional; '
            'solo organiza identidad, vehículo e historial del conductor. No hay '
            'cuenta en la nube ni login remoto.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Nombre (opcional)'),
          ),
          TextField(
            controller: _plate,
            decoration: const InputDecoration(labelText: 'Placa (opcional)'),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('Guardar perfil')),
          TextButton(
            onPressed: () => Navigator.of(context).pop<DriverProfile?>(null),
            child: const Text('Volver a modo invitado (borrar perfil)'),
          ),
        ],
      ),
    );
  }
}

/// Historial de viajes guardados localmente, con recibo, exportación y borrado
/// explícitos (solo por decisión del usuario).
class HistoryPage extends StatefulWidget {
  final LocalStore store;
  const HistoryPage({super.key, required this.store});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<TripSummary>? _trips;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final t = await widget.store.loadTrips();
    if (mounted) setState(() => _trips = t);
  }

  Future<void> _export() async {
    // Exportación solo bajo acción del usuario; sin perfil, sin trazas.
    final json = exportHistoryJson(_trips ?? const []);
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Historial copiado como JSON (sin perfil ni trazas).')));
  }

  Future<void> _deleteAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Borrar historial'),
        content: const Text(
            'Se borrarán todos los viajes guardados en este teléfono. No se puede deshacer.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Borrar todo')),
        ],
      ),
    );
    if (ok == true) {
      await widget.store.deleteAllTrips();
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final trips = _trips;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial'),
        actions: [
          IconButton(
              icon: const Icon(Icons.ios_share),
              tooltip: 'Exportar historial (JSON)',
              onPressed: trips == null || trips.isEmpty ? null : _export),
          IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Borrar historial',
              onPressed: trips == null || trips.isEmpty ? null : _deleteAll),
        ],
      ),
      body: trips == null
          ? const Center(child: CircularProgressIndicator())
          : trips.isEmpty
              ? const Center(child: Text('Aún no hay viajes completados.'))
              : ListView(
                  children: [
                    for (final t in trips.reversed)
                      ListTile(
                        title: Text(formatColones(t.amountCents)),
                        subtitle: Text(
                            '${formatDateTime(t.startedAtMs)} · ${formatKm(t.distanceMeters)}'),
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => ReceiptPage(trip: t))),
                      ),
                  ],
                ),
    );
  }
}

class ReceiptPage extends StatelessWidget {
  final TripSummary trip;
  const ReceiptPage({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recibo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: SelectableText(Receipt(trip).toText(),
            style: const TextStyle(fontFamily: 'monospace')),
      ),
    );
  }
}

/// Comparación manual: los datos de la otra persona son "introducidos
/// manualmente" y nunca modifican ningún viaje propio.
class ComparisonPage extends StatefulWidget {
  final TripSummary? lastTrip;
  const ComparisonPage({super.key, this.lastTrip});

  @override
  State<ComparisonPage> createState() => _ComparisonPageState();
}

class _ComparisonPageState extends State<ComparisonPage> {
  late final TextEditingController _own = TextEditingController(
      text: widget.lastTrip == null
          ? ''
          : widget.lastTrip!.distanceMeters.toStringAsFixed(0));
  final TextEditingController _other = TextEditingController();
  GpsQuality _q1 = GpsQuality.buena;
  GpsQuality _q2 = GpsQuality.buena;
  ComparisonResult? _result;
  String? _error;

  @override
  void dispose() {
    _own.dispose();
    _other.dispose();
    super.dispose();
  }

  void _compare() {
    final d1 = double.tryParse(_own.text.replaceAll(',', '.'));
    final d2 = double.tryParse(_other.text.replaceAll(',', '.'));
    if (d1 == null || d2 == null) {
      setState(() {
        _error = 'Ingrese distancias válidas en metros.';
        _result = null;
      });
      return;
    }
    try {
      final r = const ComparisonEngine().compare(
        distance1Meters: d1,
        distance2Meters: d2,
        quality1: _q1,
        quality2: _q2,
      );
      setState(() {
        _result = r;
        _error = null;
      });
    } on ArgumentError catch (e) {
      setState(() {
        _error = e.message.toString();
        _result = null;
      });
    }
  }

  Widget _quality(String label, GpsQuality v, ValueChanged<GpsQuality> on) =>
      DropdownButtonFormField<GpsQuality>(
        initialValue: v,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final q in GpsQuality.values)
            DropdownMenuItem(value: q, child: Text(q.name)),
        ],
        onChanged: (q) => on(q ?? v),
      );

  @override
  Widget build(BuildContext context) {
    final r = _result;
    return Scaffold(
      appBar: AppBar(title: const Text('Comparación manual')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Comparar dos mediciones',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const Text(
            'Cada persona mide en su propio teléfono. Aquí se ingresan la distancia '
            'y el monto del recibo de la otra persona como datos introducidos '
            'manualmente. Nunca modifican ningún viaje propio. Una discrepancia no '
            'es prueba de fraude.',
          ),
          TextField(
            controller: _own,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Mi distancia (m)'),
          ),
          _quality('Calidad GPS propia', _q1, (q) => setState(() => _q1 = q)),
          TextField(
            controller: _other,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText:
                    'Distancia de la otra persona (m) — introducida manualmente'),
          ),
          _quality('Calidad GPS de la otra medición', _q2,
              (q) => setState(() => _q2 = q)),
          const SizedBox(height: 16),
          FilledButton(onPressed: _compare, child: const Text('Comparar')),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          if (r != null) ...[
            const SizedBox(height: 16),
            Text('Estado: ${r.status.name}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(
                'Diferencia absoluta: ${r.absoluteDifferenceMeters.toStringAsFixed(0)} m'),
            Text(r.percentDifference == null
                ? 'Diferencia porcentual: no aplica'
                : 'Diferencia porcentual: ${r.percentDifference!.toStringAsFixed(1)} %'),
            const SizedBox(height: 8),
            Text(r.message),
          ],
        ],
      ),
    );
  }
}
