import 'package:flutter/material.dart' hide Viewport;
import 'package:trace_engine/trace_engine.dart';

/// Lienzo simple del recorrido (sin mapa base, sin red).
///
/// Solo dibuja: la distancia, el tiempo y la tarifa los calculan gps_engine y
/// fare_engine con todas las muestras aceptadas. La simplificación aplicada
/// aquí es puramente visual y nunca alimenta ningún cálculo.
class RouteCanvas extends StatelessWidget {
  /// Muestras aceptadas, ordenadas por tiempo.
  final List<TracePoint> points;

  /// Máximo de puntos que se pintan (acota el costo con viajes largos).
  final int maxDrawnPoints;

  const RouteCanvas(
      {super.key, required this.points, this.maxDrawnPoints = 500});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: points.isEmpty
          ? 'Lienzo del recorrido, sin muestras todavía'
          : 'Lienzo del recorrido con ${points.length} muestras aceptadas',
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[100],
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: points.isEmpty
            ? const Center(
                child: Text(
                  'El recorrido aparecerá aquí\n(lienzo simple, sin mapa base)',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: RoutePainter(points, maxDrawnPoints),
                    size: Size.infinite,
                  ),
                ),
              ),
      ),
    );
  }
}

class RoutePainter extends CustomPainter {
  final List<TracePoint> points;
  final int maxDrawnPoints;
  RoutePainter(this.points, this.maxDrawnPoints);

  @override
  void paint(Canvas canvas, Size size) {
    final accepted = points.where((p) => p.accepted).toList();
    if (accepted.isEmpty) return;
    final drawn = _reduce(accepted);
    final vp = Viewport.fromPoints(
      drawn,
      width: size.width,
      height: size.height,
      margin: 16,
    );
    Offset o(TracePoint p) {
      final s = vp.toScreenPoint(p);
      return Offset(s.x, s.y);
    }

    if (drawn.length > 1) {
      final path = Path()..moveTo(o(drawn.first).dx, o(drawn.first).dy);
      for (final p in drawn.skip(1)) {
        final q = o(p);
        path.lineTo(q.dx, q.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFF1A5F7A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawCircle(o(drawn.first), 5, Paint()..color = Colors.green);
    canvas.drawCircle(o(drawn.last), 7, Paint()..color = Colors.deepOrange);
  }

  /// Reduce visualmente hasta [maxDrawnPoints] aumentando la tolerancia.
  List<TracePoint> _reduce(List<TracePoint> pts) {
    var tol = PolylineSimplifier.defaultToleranceMeters;
    var out = PolylineSimplifier.simplify(pts, toleranceMeters: tol);
    var guard = 0;
    while (out.length > maxDrawnPoints && guard++ < 12) {
      tol *= 2;
      out = PolylineSimplifier.simplify(pts, toleranceMeters: tol);
    }
    return out;
  }

  @override
  bool shouldRepaint(RoutePainter old) =>
      old.points.length != points.length ||
      old.maxDrawnPoints != maxDrawnPoints;
}
