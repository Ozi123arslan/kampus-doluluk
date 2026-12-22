import 'dart:convert';

import 'package:hive_ce/hive_ce.dart';

import '../models/report.dart';
import '../models/venue.dart';

/// Telefondaki yerel veritabanı (Hive). Anahtar → metin (JSON) saklar.
/// İnternet yokken uygulama son bilinen durumu buradan gösterir.
class LocalCache {
  LocalCache(this._box);
  final Box<String> _box;

  // --- Mekanlar ---
  Future<void> saveVenues(List<Venue> venues) =>
      _box.put('venues', jsonEncode({for (final v in venues) v.id: v.toMap()}));

  List<Venue>? readVenues() {
    final raw = _box.get('venues');
    if (raw == null) return null;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return [for (final e in map.entries) Venue.fromMap(e.key, e.value as Map<String, dynamic>)];
  }

  // --- Bildirimler ve sunucudan en son ne zaman alındıkları ---
  Future<void> saveReports(List<Report> reports, DateTime syncedAt) async {
    await _box.put('reports', jsonEncode([for (final r in reports) r.toJson()]));
    await saveSyncedAt(syncedAt);
  }

  Future<void> saveSyncedAt(DateTime time) => _box.put('syncedAt', time.toIso8601String());

  List<Report> readReports() {
    final raw = _box.get('reports');
    if (raw == null) return const [];
    return [for (final r in jsonDecode(raw) as List) Report.fromJson(r as Map<String, dynamic>)];
  }

  DateTime? readSyncedAt() {
    final raw = _box.get('syncedAt');
    return raw == null ? null : DateTime.parse(raw);
  }

  // --- Ayarlar ---
  bool readDemoMode() => _box.get('demoMode') == 'true';
  Future<void> saveDemoMode(bool value) => _box.put('demoMode', '$value');
}
