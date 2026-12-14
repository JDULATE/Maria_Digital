import 'package:trip_domain/trip_domain.dart';

import 'money.dart';

/// Leyenda fija obligatoria en todo recibo.
const String receiptDisclaimer =
    'PROTOTIPO / INFORMATIVO — no sustituye el taxímetro oficial autorizado; '
    'una discrepancia no es prueba de fraude';

/// Recibo determinista generado a partir de un [TripSummary] inmutable.
///
/// El mismo summary (y mismo [utcOffsetMinutes]) produce el mismo texto byte a
/// byte. No usa la hora actual ni datos externos.
class Receipt {
  final TripSummary summary;
  final int utcOffsetMinutes;

  const Receipt(this.summary, {this.utcOffsetMinutes = -360});

  /// Texto del recibo en español.
  String toText() {
    final s = summary;
    final lines = <String>[
      'RECIBO DE VIAJE — María Digital',
      '================================',
      'ID de viaje: ${s.tripId}',
      'Inicio: ${formatDateTime(s.startedAtMs, offsetMinutes: utcOffsetMinutes)}',
      'Fin: ${formatDateTime(s.finishedAtMs, offsetMinutes: utcOffsetMinutes)}',
      'Duración: ${formatDuration(s.durationSeconds)}',
      'Distancia: ${formatKm(s.distanceMeters)}',
      'Importe: ${formatColones(s.amountCents)}',
      'Categoría tarifaria: ${s.tariffCategory}',
      'Paquete tarifario: ${s.tariffPackageId}',
      'Versión del paquete: ${s.tariffPackageVersion}',
      'Calidad GPS: ${s.gpsQuality}',
      'Integridad: ${s.integrityValid ? 'verificada' : 'NO verificada'}',
      '--------------------------------',
      receiptDisclaimer,
    ];
    return '${lines.join('\n')}\n';
  }
}
