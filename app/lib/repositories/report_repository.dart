import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/config.dart';
import '../data/local_cache.dart';
import '../models/occupancy.dart';
import '../models/report.dart';

/// Bildirimler + bunların ne kadar güncel olduğu bilgisi.
class ReportFeed {
  const ReportFeed({required this.reports, required this.syncedAt, required this.isOffline});
  final List<Report> reports;
  final DateTime? syncedAt; // sunucuyla son görüşme zamanı
  final bool isOffline;
}

/// Bu mekana 15 dakika içinde zaten bildirim yapılmışsa fırlatılır.
class AlreadyReportedException implements Exception {}

/// Bildirim verisinin nereden geldiğini bilen TEK yer.
class ReportRepository {
  ReportRepository(this._db, this._cache);
  final FirebaseFirestore _db;
  final LocalCache _cache;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('reports');

  /// En uzun pencere spor salonunda: 20 dk × 4,5 = 90 dk.
  /// Bütün mekanların son 90 dakikalık bildirimlerini TEK sorguyla dinliyoruz;
  /// hangi bildirimin hesaba gireceğine formül karar veriyor.
  static const window = Duration(minutes: 90);

  /// Canlı bildirim akışı. Firestore'a ulaşılamazsa (`isFromCache`)
  /// telefondaki (Hive) son bildirimler "çevrimdışı" işaretiyle verilir.
  Stream<ReportFeed> watchRecentReports() async* {
    // Açılışta kayıtlı bilgiyi hemen göster; henüz çevrimdışı demiyoruz.
    if (_cache.readSyncedAt() != null) yield _fromCache(isOffline: false);

    final since = Timestamp.fromDate(DateTime.now().subtract(window));
    final snapshots = _col
        .where('createdAt', isGreaterThan: since)
        .snapshots(includeMetadataChanges: true);

    var wasOnline = false;
    await for (final snap in snapshots) {
      if (snap.metadata.isFromCache) {
        // Bağlantı şu an koptuysa elimizdeki bilgi şu ana kadar günceldi.
        if (wasOnline) await _cache.saveSyncedAt(DateTime.now());
        wasOnline = false;
        yield _fromCache(isOffline: true);
      } else {
        wasOnline = true;
        final now = DateTime.now();
        final reports = snap.docs.map(Report.fromFirestore).toList();
        await _cache.saveReports(reports, now);
        yield ReportFeed(reports: reports, syncedAt: now, isOffline: false);
      }
    }
  }

  ReportFeed _fromCache({required bool isOffline}) => ReportFeed(
    reports: _cache.readReports(),
    syncedAt: _cache.readSyncedAt(),
    isOffline: isOffline,
  );

  /// Bildirimi yazar. Belge kimliği "kullanıcı_mekan_15dakikalıkDilim" olduğu
  /// için aynı dilimde ikinci belge oluşturulamaz: 15 dakika kuralını
  /// uygulama atlatılsa bile Firestore korur.
  ///
  /// Transaction kullanıyoruz çünkü sadece sunucuya ulaşınca tamamlanır;
  /// çevrimdışıyken bildirim sıraya girip saatler sonra gönderilmez.
  Future<void> addReport({
    required String venueId,
    required String userId,
    required OccupancyLevel level,
  }) async {
    final now = DateTime.now();
    final slot = now.millisecondsSinceEpoch ~/ AppConfig.reportCooldown.inMilliseconds;
    final doc = _col.doc('${userId}_${venueId}_$slot');
    final report = Report(
      id: doc.id,
      venueId: venueId,
      userId: userId,
      level: level,
      createdAt: now,
    );
    await _db
        .runTransaction((tx) async {
          final existing = await tx.get(doc);
          if (existing.exists) throw AlreadyReportedException();
          tx.set(doc, report.toFirestore());
        })
        .timeout(const Duration(seconds: 12));
  }
}
