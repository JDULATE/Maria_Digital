import 'trace_point.dart';

/// Punto en coordenadas de pantalla (píxeles).
///
/// Usado solo para posicionar puntos del trazo en el lienzo de dibujo.
class ScreenPoint {
  /// Coordenada X en píxeles.
  final double x;

  /// Coordenada Y en píxeles.
  final double y;

  const ScreenPoint({required this.x, required this.y});

  @override
  String toString() => 'ScreenPoint(x=$x, y=$y)';
}

/// Viewport para transformar coordenadas geográficas a píxeles de pantalla.
///
/// Calcula los límites del recorrido y una transformación affine para
/// dibujar los puntos en un lienzo rectangular, con un margen configurable.
/// Nunca se usa para medir distancia: solo para posicionar puntos en el
/// lienzo de dibujo.
class Viewport {
  /// Ancho del lienzo en píxeles.
  final double width;

  /// Alto del lienzo en píxeles.
  final double height;

  /// Margen en píxeles alrededor del recorrido.
  final double margin;

  /// Longitud mínima del conjunto de puntos.
  final double minLon;

  /// Longitud máxima del conjunto de puntos.
  final double maxLon;

  /// Latitud mínima del conjunto de puntos.
  final double minLat;

  /// Latitud máxima del conjunto de puntos.
  final double maxLat;

  /// Factor de escala (píxeles por grado, preservando aspect ratio).
  final double scale;

  /// Desplazamiento X para centrar el recorrido.
  final double offsetX;

  /// Desplazamiento Y para centrar el recorrido.
  final double offsetY;

  Viewport._({
    required this.hasPoints,
    required this.width,
    required this.height,
    required this.margin,
    required this.minLon,
    required this.maxLon,
    required this.minLat,
    required this.maxLat,
    required this.scale,
    required this.offsetX,
    required this.offsetY,
  });

  /// Crea un viewport a partir de una lista de puntos y el tamaño del lienzo.
  ///
  /// Si todos los puntos tienen la misma coordenada, se crea un viewport
  /// degenerado centrado en ese punto.
  factory Viewport.fromPoints(
    List<TracePoint> points, {
    required double width,
    required double height,
    double margin = 20.0,
  }) {
    if (points.isEmpty) {
      return Viewport._(
        hasPoints: false,
        width: width,
        height: height,
        margin: margin,
        minLon: 0.0,
        maxLon: 0.0,
        minLat: 0.0,
        maxLat: 0.0,
        scale: 1.0,
        offsetX: width / 2,
        offsetY: height / 2,
      );
    }

    double minLon = points.first.longitude;
    double maxLon = points.first.longitude;
    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;

    for (final p in points.skip(1)) {
      if (p.longitude < minLon) minLon = p.longitude;
      if (p.longitude > maxLon) maxLon = p.longitude;
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
    }

    final hasExtent = maxLon != minLon || maxLat != minLat;

    // Si todos los puntos son iguales, crear un pequeño área alrededor.
    if (maxLon == minLon) {
      maxLon = minLon + 0.0001;
    }
    if (maxLat == minLat) {
      maxLat = minLat + 0.0001;
    }

    final usableWidth = width - 2 * margin;
    final usableHeight = height - 2 * margin;

    final lonSpan = maxLon - minLon;
    final latSpan = maxLat - minLat;

    final scaleX = usableWidth / lonSpan;
    final scaleY = usableHeight / latSpan;

    // Usar la escala menor para preservar proporciones (aspect ratio).
    final scale = scaleX < scaleY ? scaleX : scaleY;

    final scaledWidth = lonSpan * scale;
    final scaledHeight = latSpan * scale;

    final offsetX = margin + (usableWidth - scaledWidth) / 2 - minLon * scale;
    final offsetY = margin + (usableHeight - scaledHeight) / 2 + maxLat * scale;

    return Viewport._(
      hasPoints: hasExtent,
      width: width,
      height: height,
      margin: margin,
      minLon: minLon,
      maxLon: maxLon,
      minLat: minLat,
      maxLat: maxLat,
      scale: scale,
      offsetX: offsetX,
      offsetY: offsetY,
    );
  }

  /// Convierte una longitud a coordenada X en píxeles.
  double lonToX(double longitude) => offsetX + longitude * scale;

  /// Convierte una latitud a coordenada Y en píxeles.
  /// La latitud se invierte porque en pantalla Y crece hacia abajo.
  double latToY(double latitude) => offsetY - latitude * scale;

  /// Convierte un TracePoint a coordenadas de pantalla.
  ScreenPoint toScreenPoint(TracePoint p) =>
      ScreenPoint(x: lonToX(p.longitude), y: latToY(p.latitude));

  /// Indica si el recorrido tiene extensión real (más de un punto distinto).
  final bool hasPoints;
}
