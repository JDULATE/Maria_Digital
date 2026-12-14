/// Punto de trazo del recorrido.
///
/// Representa una muestra GPS aceptada proyectada al lienzo de dibujo.
/// Nunca se usa para calcular distancia (eso lo hace gps_engine), solo para
/// dibujar el recorrido visualmente.
class TracePoint {
  /// Latitud en grados decimales.
  final double latitude;

  /// Longitud en grados decimales.
  final double longitude;

  /// Si la muestra fue aceptada por el motor GPS (solo aceptadas se dibujan).
  final bool accepted;

  /// Marca de tiempo del proveedor (ms desde epoch).
  final int providerTimeMs;

  const TracePoint({
    required this.latitude,
    required this.longitude,
    this.accepted = true,
    required this.providerTimeMs,
  });

  @override
  String toString() {
    return 'TracePoint(lat=$latitude, lon=$longitude, accepted=$accepted)';
  }
}
