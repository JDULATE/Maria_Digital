import 'anomaly_code.dart';

/// Reporte por muestra de la señal de ubicación simulada de la plataforma
/// (p. ej. isMocked/isFromMockProvider). La capa de plataforma lo llena; este
/// modelo es puro.
class MockLocationSignal {
  const MockLocationSignal({required this.sampleIndex, required this.isMocked});

  final int sampleIndex;
  final bool isMocked;

  /// Texto aclaratorio obligatorio.
  static const String disclaimer =
      'Es una señal reportada por la plataforma, no una prueba. Un '
      'dispositivo con root o jailbreak puede ocultarla, y su ausencia no '
      'garantiza que la ubicación sea real.';

  /// Resume las muestras: [AnomalyCode.ubicacionSimuladaReportada] si alguna
  /// fue marcada; null si ninguna (o si no hay muestras).
  static AnomalyCode? summarize(Iterable<MockLocationSignal> samples) {
    for (final s in samples) {
      if (s.isMocked) return AnomalyCode.ubicacionSimuladaReportada;
    }
    return null;
  }

  /// Cantidad de muestras marcadas.
  static int markedCount(Iterable<MockLocationSignal> samples) =>
      samples.where((s) => s.isMocked).length;
}
