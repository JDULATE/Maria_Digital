import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:trip_domain/trip_domain.dart';
import 'package:trip_export/trip_export.dart';

/// Almacén local de viajes y perfil. Solo inserción y borrado de viajes:
/// un viaje guardado nunca se edita (regla 5 de AGENTS.md).
abstract class LocalStore {
  Future<List<TripSummary>> loadTrips();
  Future<void> addTrip(TripSummary trip);
  Future<void> deleteTrip(String tripId);
  Future<void> deleteAllTrips();
  Future<DriverProfile?> loadProfile();
  Future<void> saveProfile(DriverProfile? profile); // null = modo invitado
  Future<String?> getSetting(String key);
  Future<void> setSetting(String key, String value);
}

class InMemoryStore implements LocalStore {
  final List<TripSummary> _trips = [];
  DriverProfile? _profile;

  @override
  Future<List<TripSummary>> loadTrips() async => List.of(_trips);
  @override
  Future<void> addTrip(TripSummary trip) async => _trips.add(trip);
  @override
  Future<void> deleteTrip(String id) async =>
      _trips.removeWhere((t) => t.tripId == id);
  @override
  Future<void> deleteAllTrips() async => _trips.clear();
  @override
  Future<DriverProfile?> loadProfile() async => _profile;
  @override
  Future<void> saveProfile(DriverProfile? p) async => _profile = p;
  final Map<String, String> _settings = {};
  @override
  Future<String?> getSetting(String key) async => _settings[key];
  @override
  Future<void> setSetting(String key, String value) async =>
      _settings[key] = value;
}

/// SQLite local (ADR-0003). Sin red. Migraciones versionadas y probadas.
class SqliteStore implements LocalStore {
  static const int schemaVersion = 2;

  /// Migración i crea/actualiza el esquema hacia la versión i+1.
  static const List<List<String>> migrations = [
    [
      '''CREATE TABLE trips (
        trip_id TEXT PRIMARY KEY,
        started_at_ms INTEGER NOT NULL,
        finished_at_ms INTEGER NOT NULL,
        duration_seconds INTEGER NOT NULL,
        distance_meters REAL NOT NULL,
        amount_cents INTEGER NOT NULL,
        tariff_category TEXT NOT NULL,
        tariff_package_id TEXT NOT NULL,
        tariff_package_version TEXT NOT NULL,
        gps_quality TEXT NOT NULL,
        accepted_samples INTEGER NOT NULL,
        rejected_samples INTEGER NOT NULL,
        anomaly_codes TEXT NOT NULL,
        has_long_gap INTEGER NOT NULL,
        integrity_hash TEXT,
        integrity_valid INTEGER NOT NULL
      )''',
      'CREATE TABLE profile (id INTEGER PRIMARY KEY CHECK (id = 1), data TEXT NOT NULL)',
    ],
    // v2: ajustes locales (p. ej. mostrar mapa offline).
    [
      'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
    ],
  ];

  final Database _db;
  SqliteStore._(this._db);

  /// Abre (o crea) la base en [path] con la fábrica global de sqflite.
  static Future<SqliteStore> open(String path) async {
    final db = await openDatabase(
      path,
      version: schemaVersion,
      onCreate: (db, v) => _migrate(db, 0, v),
      onUpgrade: (db, from, to) => _migrate(db, from, to),
    );
    return SqliteStore._(db);
  }

  static Future<void> _migrate(Database db, int from, int to) async {
    for (var i = from; i < to; i++) {
      for (final sql in migrations[i]) {
        await db.execute(sql);
      }
    }
  }

  Future<void> close() => _db.close();

  @override
  Future<List<TripSummary>> loadTrips() async {
    final rows = await _db.query('trips', orderBy: 'started_at_ms ASC');
    return rows.map((r) {
      final m = Map<String, dynamic>.from(r);
      m['anomaly_codes'] = (jsonDecode(m['anomaly_codes'] as String) as List);
      return TripSummary.fromMap(m);
    }).toList();
  }

  @override
  Future<void> addTrip(TripSummary trip) async {
    final m = trip.toMap();
    m['anomaly_codes'] = jsonEncode(trip.anomalyCodes);
    // Sin ConflictAlgorithm.replace: un viaje existente no se sobrescribe.
    await _db.insert('trips', m, conflictAlgorithm: ConflictAlgorithm.abort);
  }

  @override
  Future<void> deleteTrip(String id) =>
      _db.delete('trips', where: 'trip_id = ?', whereArgs: [id]);

  @override
  Future<void> deleteAllTrips() => _db.delete('trips');

  @override
  Future<DriverProfile?> loadProfile() async {
    final rows = await _db.query('profile');
    if (rows.isEmpty) return null;
    final m = jsonDecode(rows.first['data'] as String) as Map<String, dynamic>;
    return DriverProfile(
      name: m['name'] as String?,
      plate: m['plate'] as String?,
      tariffCategory: m['tariff_category'] as String,
      vehicleMake: m['vehicle_make'] as String?,
      vehicleModel: m['vehicle_model'] as String?,
      vehicleYear: m['vehicle_year'] as int?,
    );
  }

  @override
  Future<void> saveProfile(DriverProfile? p) async {
    if (p == null) {
      await _db.delete('profile');
      return;
    }
    await _db.insert(
      'profile',
      {'id': 1, 'data': jsonEncode(p.toMap())},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<String?> getSetting(String key) async {
    final r = await _db.query('settings', where: 'key = ?', whereArgs: [key]);
    return r.isEmpty ? null : r.first['value'] as String;
  }

  @override
  Future<void> setSetting(String key, String value) => _db.insert(
        'settings',
        {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
}
