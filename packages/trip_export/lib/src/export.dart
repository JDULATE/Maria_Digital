import 'dart:convert';

import 'package:trip_domain/trip_domain.dart';

import 'driver_profile.dart';

/// Versión del esquema de exportación.
const int exportSchemaVersion = 1;

/// Opciones de exportación (se ejecuta solo por decisión explícita del usuario).
///
/// Privacidad: por defecto NO se incluye el perfil ni trazas/coordenadas.
/// El exportador nunca recibe trazas ni coordenadas: este paquete no tiene
/// acceso a ellas, por lo que `TripSummary` solo aporta agregados.
class ExportOptions {
  /// Incluir datos del perfil (nombre, placa, vehículo). Por defecto false.
  final bool includeProfile;

  const ExportOptions({this.includeProfile = false});
}

/// Campos exportados por viaje (orden de columnas CSV; claves JSON ordenadas
/// alfabéticamente en el objeto):
///
/// - trip_id: identificador del viaje
/// - started_at_ms / finished_at_ms: epoch ms
/// - duration_seconds: segundos
/// - distance_meters: metros (número)
/// - amount_cents: importe en centavos de colón (entero)
/// - tariff_category, tariff_package_id, tariff_package_version
/// - gps_quality, accepted_samples, rejected_samples
/// - anomaly_codes: lista (CSV: unidos por `|`)
/// - has_long_gap, integrity_valid: booleanos
/// - integrity_hash: hash o vacío
const List<String> exportColumns = [
  'trip_id',
  'started_at_ms',
  'finished_at_ms',
  'duration_seconds',
  'distance_meters',
  'amount_cents',
  'tariff_category',
  'tariff_package_id',
  'tariff_package_version',
  'gps_quality',
  'accepted_samples',
  'rejected_samples',
  'anomaly_codes',
  'has_long_gap',
  'integrity_valid',
  'integrity_hash',
];

/// Columnas de perfil, solo si includeProfile.
const List<String> profileColumns = [
  'profile_name',
  'profile_plate',
  'profile_tariff_category',
  'profile_vehicle_make',
  'profile_vehicle_model',
  'profile_vehicle_year',
];

Map<String, Object?> _tripMap(TripSummary s) => {
      'trip_id': s.tripId,
      'started_at_ms': s.startedAtMs,
      'finished_at_ms': s.finishedAtMs,
      'duration_seconds': s.durationSeconds,
      'distance_meters': s.distanceMeters,
      'amount_cents': s.amountCents,
      'tariff_category': s.tariffCategory,
      'tariff_package_id': s.tariffPackageId,
      'tariff_package_version': s.tariffPackageVersion,
      'gps_quality': s.gpsQuality,
      'accepted_samples': s.acceptedSamples,
      'rejected_samples': s.rejectedSamples,
      'anomaly_codes': List<String>.from(s.anomalyCodes),
      'has_long_gap': s.hasLongGap,
      'integrity_valid': s.integrityValid,
      'integrity_hash': s.integrityHash,
    };

Object? _sortDeep(Object? v) {
  if (v is Map) {
    final keys = v.keys.cast<String>().toList()..sort();
    return {for (final k in keys) k: _sortDeep(v[k])};
  }
  if (v is List) return v.map(_sortDeep).toList();
  return v;
}

Map<String, Object?> _profileMap(DriverProfile p) => {
      'name': p.name,
      'plate': p.plate,
      'tariff_category': p.tariffCategory,
      'vehicle_make': p.vehicleMake,
      'vehicle_model': p.vehicleModel,
      'vehicle_year': p.vehicleYear,
    };

String _json(Map<String, Object?> doc) =>
    '${const JsonEncoder.withIndent('  ').convert(_sortDeep(doc))}\n';

Map<String, Object?> _doc(
  List<TripSummary> trips,
  DriverProfile? profile,
  ExportOptions options,
) {
  final doc = <String, Object?>{
    'schema_version': exportSchemaVersion,
    'trips': trips.map(_tripMap).toList(),
  };
  if (options.includeProfile && profile != null) {
    doc['profile'] = _profileMap(profile);
  }
  return doc;
}

/// JSON de un viaje (claves ordenadas, `schema_version`, lista `trips` de 1).
String exportTripJson(
  TripSummary trip, {
  DriverProfile? profile,
  ExportOptions options = const ExportOptions(),
}) =>
    _json(_doc([trip], profile, options));

/// JSON del historial.
String exportHistoryJson(
  List<TripSummary> trips, {
  DriverProfile? profile,
  ExportOptions options = const ExportOptions(),
}) =>
    _json(_doc(trips, profile, options));

/// Escapa un campo CSV (RFC 4180): comillas dobles si hay `,`, `"`, CR o LF.
String csvEscape(String field) {
  if (field.contains(',') ||
      field.contains('"') ||
      field.contains('\n') ||
      field.contains('\r')) {
    return '"${field.replaceAll('"', '""')}"';
  }
  return field;
}

/// CSV del historial (cabecera + una fila por viaje, saltos `\r\n`).
String exportHistoryCsv(
  List<TripSummary> trips, {
  DriverProfile? profile,
  ExportOptions options = const ExportOptions(),
}) {
  final withProfile = options.includeProfile && profile != null;
  final header = [...exportColumns, if (withProfile) ...profileColumns];
  final buf = StringBuffer()..write('${header.map(csvEscape).join(',')}\r\n');
  for (final t in trips) {
    final m = _tripMap(t);
    final cells = <String>[
      for (final c in exportColumns)
        c == 'anomaly_codes'
            ? (m[c]! as List).join('|')
            : (m[c] ?? '').toString(),
      if (withProfile)
        for (final v in _profileMap(profile).values) (v ?? '').toString(),
    ];
    buf.write('${cells.map(csvEscape).join(',')}\r\n');
  }
  return buf.toString();
}

/// CSV de un solo viaje.
String exportTripCsv(
  TripSummary trip, {
  DriverProfile? profile,
  ExportOptions options = const ExportOptions(),
}) =>
    exportHistoryCsv([trip], profile: profile, options: options);
