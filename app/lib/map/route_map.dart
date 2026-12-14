import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:trace_engine/trace_engine.dart';

/// Recorrido sobre un mapa vectorial offline (solo visual: no mide nada).
class RouteMap extends StatefulWidget {
  final String style;
  final List<TracePoint> points;
  const RouteMap({super.key, required this.style, required this.points});

  @override
  State<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends State<RouteMap> {
  MapLibreMapController? _c;
  bool _ready = false;
  int _lastCount = -1;

  @override
  void didUpdateWidget(RouteMap old) {
    super.didUpdateWidget(old);
    _sync();
  }

  Future<void> _sync() async {
    final c = _c;
    if (c == null || !_ready) return;
    final pts = widget.points.where((p) => p.accepted).toList();
    if (pts.length == _lastCount) return;
    _lastCount = pts.length;
    final coords = [
      for (final p in pts) [p.longitude, p.latitude]
    ];
    await c.setGeoJsonSource('route', {
      'type': 'FeatureCollection',
      'features': [
        if (coords.length > 1)
          {
            'type': 'Feature',
            'properties': {},
            'geometry': {'type': 'LineString', 'coordinates': coords},
          }
      ],
    });
    if (pts.isNotEmpty) {
      final last = pts.last;
      await c.setGeoJsonSource('pos', {
        'type': 'FeatureCollection',
        'features': [
          {
            'type': 'Feature',
            'properties': {},
            'geometry': {
              'type': 'Point',
              'coordinates': [last.longitude, last.latitude]
            },
          }
        ],
      });
      await c.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(last.latitude, last.longitude), 16),
        duration: const Duration(milliseconds: 600),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          MapLibreMap(
            styleString: widget.style,
            initialCameraPosition: const CameraPosition(
                target: LatLng(10.0163, -84.2116), zoom: 14), // Alajuela
            onMapCreated: (c) => _c = c,
            onStyleLoadedCallback: () {
              _ready = true;
              _sync();
            },
            compassEnabled: false,
            rotateGesturesEnabled: false,
            tiltGesturesEnabled: false,
            attributionButtonPosition: AttributionButtonPosition.topRight,
          ),
          const Positioned(
            left: 8,
            bottom: 4,
            child: Text(
              '© OpenMapTiles © OpenStreetMap contributors',
              style: TextStyle(fontSize: 9, color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }
}
