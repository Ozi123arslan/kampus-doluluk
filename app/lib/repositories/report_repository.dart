import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/occupancy.dart';
import '../models/report.dart';

/// Bildirim verisinin nereden geldiğini bilen TEK yer.
class ReportRepository {
  ReportRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('reports');

  /// En uzun pencere spor salonunda: 20 dk × 4,5 = 90 dk.
  /// Bütün mekanların son 90 dakikalık bildirimlerini TEK sorguyla dinliyoruz;
  /// hangi bildirimin hesaba gireceğine formül karar veriyor.
  static const window = Duration(minutes: 90);

  Stream<List<Report>> watchRecentReports() {
    final since = Timestamp.fromDate(DateTime.now().subtract(window));
    return _col
        .where('createdAt', isGreaterThan: since)
        .snapshots()
        .map((snap) => snap.docs.map(Report.fromFirestore).toList());
  }

  Future<void> addReport({
    required String venueId,
    required String userId,
    required OccupancyLevel level,
  }) {
    final report = Report(
      id: '',
      venueId: venueId,
      userId: userId,
      level: level,
      createdAt: DateTime.now(),
    );
    return _col.add(report.toFirestore());
  }
}
