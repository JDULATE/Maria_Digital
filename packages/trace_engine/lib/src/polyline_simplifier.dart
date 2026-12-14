import 'trace_point.dart';
import 'dart:math';

/// Simplificador de polyline para dibujo del recorrido.
///
/// Usa el algoritmo de Douglas-Peucker para reducir el número de puntos
/// que se dibujan en el lienzo, sin afectar el cálculo de distancia
/// (que se hace con todas las muestras aceptadas en gps_engine).
///
/// La simplificación es solo visual: nunca se usa para medir, tarifar ni
/// generar recibos. Se aplica con un umbral de tolerancia en metros.
class PolylineSimplifier {
  /// Umbral de tolerancia predeterminado en metros para la simplificación.
  /// Puntos dentro de este radio se eliminan del dibujo.
  static const double defaultToleranceMeters = 5.0;

  /// Simplifica una lista de puntos usando Douglas-Peucker.
  ///
  /// [points] puntos de entrada ordenados por tiempo.
  /// [toleranceMeters] tolerancia en metros. Mayor = más simplificación.
  ///
  /// Devuelve una sublista de los puntos originales (los índices se
  /// conservan, no se crean puntos nuevos).
  static List<TracePoint> simplify(
    List<TracePoint> points, {
    double toleranceMeters = defaultToleranceMeters,
  }) {
    if (points.length <= 2) return List<TracePoint>.from(points);

    final keep = <bool>[];
    for (var i = 0; i < points.length; i++) keep.add(false);
    keep[0] = true;
    keep[points.length - 1] = true;

    _simplifyRecursive(points, 0, points.length - 1, toleranceMeters, keep);

    return points
        .asMap()
        .entries
        .where((e) => keep[e.key])
        .map((e) => e.value)
        .toList();
  }

  static void _simplifyRecursive(
    List<TracePoint> points,
    int start,
    int end,
    double toleranceMeters,
    List<bool> keep,
  ) {
    if (end - start <= 1) return;

    double maxDist = 0.0;
    int index = start;

    for (var i = start + 1; i < end; i++) {
      final d = _perpendicularDistanceMeters(
        points[i],
        points[start],
        points[end],
      );
      if (d > maxDist) {
        maxDist = d;
        index = i;
      }
    }

    if (maxDist > toleranceMeters) {
      keep[index] = true;
      _simplifyRecursive(points, start, index, toleranceMeters, keep);
      _simplifyRecursive(points, index, end, toleranceMeters, keep);
    }
  }

  /// Distancia perpendicular desde [p] a la línea [lineStart]-[lineEnd]
  /// en metros, usando aproximación equirectangular (suficiente para dibujo).
  static double _perpendicularDistanceMeters(
    TracePoint p,
    TracePoint lineStart,
    TracePoint lineEnd,
  ) {
    // Si la línea es un punto, distancia directa.
    if (lineStart.latitude == lineEnd.latitude &&
        lineStart.longitude == lineEnd.longitude) {
      return _distanceMeters(p, lineStart);
    }

    // Proyectar p sobre la línea en coordenadas equirectangulares aproximadas.
    final lat1 = _degreesToRadians(lineStart.latitude);
    final lon1 = _degreesToRadians(lineStart.longitude);
    final lat2 = _degreesToRadians(lineEnd.latitude);
    final lon2 = _degreesToRadians(lineEnd.longitude);
    final latP = _degreesToRadians(p.latitude);
    final lonP = _degreesToRadians(p.longitude);

    // Vector de la línea en metros (equirectangular).
    const earthRadiusMeters = 6371000.0;
    final dx = (lon2 - lon1) * earthRadiusMeters * cos(lat1);
    final dy = (lat2 - lat1) * earthRadiusMeters;

    // Vector desde start a p.
    final dpx = (lonP - lon1) * earthRadiusMeters * cos(lat1);
    final dpy = (latP - lat1) * earthRadiusMeters;

    // Producto punto para encontrar la proyección.
    final lineLenSq = dx * dx + dy * dy;
    if (lineLenSq == 0.0) return _distanceMeters(p, lineStart);

    final t = ((dpx * dx + dpy * dy) / lineLenSq).clamp(0.0, 1.0);

    // Punto más cercano en la línea.
    final closestX = lon1 + t * (lon2 - lon1);
    final closestY = lat1 + t * (lat2 - lat1);

    final closest = TracePoint(
      latitude: _radiansToDegrees(closestY),
      longitude: _radiansToDegrees(closestX),
      providerTimeMs: p.providerTimeMs,
    );

    return _distanceMeters(p, closest);
  }

  static double _distanceMeters(TracePoint a, TracePoint b) {
    // Fórmula de Haversine simplificada para distancias cortas.
    const earthRadiusMeters = 6371000.0;
    final lat1Rad = _degreesToRadians(a.latitude);
    final lat2Rad = _degreesToRadians(b.latitude);
    final deltaLat = _degreesToRadians(b.latitude - a.latitude);
    final deltaLon = _degreesToRadians(b.longitude - a.longitude);

    final hav = sin(deltaLat / 2) * sin(deltaLat / 2) +
        cos(lat1Rad) * cos(lat2Rad) * sin(deltaLon / 2) * sin(deltaLon / 2);
    final c = 2 * asin(sqrt(hav));

    return earthRadiusMeters * c;
  }

  static double _degreesToRadians(double degrees) =>
      degrees * 3.141592653589793 / 180.0;

  static double _radiansToDegrees(double radians) =>
      radians * 180.0 / 3.141592653589793;
}
