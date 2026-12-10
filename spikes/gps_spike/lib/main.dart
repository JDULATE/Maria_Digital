import 'dart:async';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter/material.dart'; // ignore: deprecated_member_use
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const SpikeApp());
}

class SpikeApp extends StatelessWidget {
  const SpikeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'GPS Spike',
      home: SpikeHome(),
    );
  }
}

class SpikeHome extends StatefulWidget {
  const SpikeHome({super.key});

  @override
  State<SpikeHome> createState() => _SpikeHomeState();
}

class _SpikeHomeState extends State<SpikeHome> {
  StreamSubscription<Position>? _sub;
  final List<List<dynamic>> _rows = <List<dynamic>>[
    <dynamic>[
      'seq',
      'provider_time_ms',
      'received_monotonic_ms',
      'lat',
      'lon',
      'accuracy_m',
      'speed_mps',
      'heading_deg',
    ],
  ];
  int _seq = 0;
  bool _running = false;
  String _status = 'inactivo';

  Future<void> _start() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      final req = await Geolocator.requestPermission();
      if (req == LocationPermission.denied ||
          req == LocationPermission.deniedForever) {
        setState(() => _status = 'permiso denegado');
        return;
      }
    }
    setState(() {
      _running = true;
      _status = 'activo';
    });
    _sub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 0,
      ),
    ).listen((Position p) {
      final received = DateTime.now().millisecondsSinceEpoch;
      setState(() {
        _seq += 1;
        _rows.add(<dynamic>[
          _seq,
          p.timestamp.millisecondsSinceEpoch,
          received,
          p.latitude,
          p.longitude,
          p.accuracy,
          p.speed,
          p.heading,
        ]);
      });
    });
  }

  Future<void> _stop() async {
    await _sub?.cancel();
    _sub = null;
    setState(() {
      _running = false;
      _status = 'detenido';
    });
  }

  Future<void> _export() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/gps_spike_${DateTime.now().millisecondsSinceEpoch}.csv');
    final text = Csv().encode(_rows);
    await file.writeAsString(text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Exportado: ${file.path}')),
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GPS Spike (Fase 0B)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Estado: $_status'),
            Text('Muestras: ${_rows.length - 1}'),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                ElevatedButton(
                  onPressed: _running ? null : _start,
                  child: const Text('Iniciar'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _running ? _stop : null,
                  child: const Text('Detener'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _export,
                  child: const Text('Exportar CSV'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Mantener pantalla activa manualmente. Sin red. '
              'Registrar dispositivo, SO, clima y obstrucciones en el informe.',
            ),
          ],
        ),
      ),
    );
  }
}
