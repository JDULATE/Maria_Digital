import 'package:gps_engine/gps_engine.dart';
import 'package:integrity/integrity.dart';

/// Resultado de sellar un viaje con la cadena SHA-256 local.
///
/// Es una señal de consistencia interna: no es sello de tiempo de un tercero
/// ni protege contra quien controla todo el dispositivo.
class SealedTrip {
  final String? lastHash;
  final bool valid;
  const SealedTrip(this.lastHash, this.valid);
}

SealedTrip sealTrip({
  required String tripId,
  required List<GpsSample> samples,
  required int endedAtMs,
  required int amountCents,
  required double distanceMeters,
}) {
  final records = <ChainRecord>[];
  var prev = '';
  var seq = 0;
  void add(ChainRecord r) {
    IntegrityChain.sealRecord(r);
    records.add(r);
    prev = r.currentHash!;
  }

  for (final s in samples) {
    add(IntegrityChain.gpsSampleRecord(
      tripId: tripId,
      sequence: ++seq,
      timestampMs: s.providerTimeMs,
      previousHash: prev,
      content: {
        'lat': s.latitude,
        'lon': s.longitude,
        'acc': s.accuracyMeters,
        'spd': s.speedMps,
        'mock': s.isMocked,
      },
    ));
  }
  add(IntegrityChain.tripEventRecord(
    tripId: tripId,
    sequence: ++seq,
    eventType: 'trip_end',
    timestampMs: endedAtMs,
    previousHash: prev,
    content: {'amount_cents': amountCents, 'distance_m': distanceMeters},
  ));
  final v = IntegrityChain.verifyChain(records);
  return SealedTrip(records.last.currentHash, v.isValid);
}
