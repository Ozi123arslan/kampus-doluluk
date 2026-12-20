import 'dart:math';

import '../models/occupancy.dart';
import '../models/report.dart';

/// Doluluk formülü. Saf bir fonksiyon: Firebase'i, ekranı, saati bilmez;
/// ne verirsen onunla hesaplar. Bu yüzden otomatik test edilebilir.
///
/// 1) Her bildirime yaşına göre ağırlık: w = 0,5 ^ (yaş / yarı ömür)
/// 2) Doluluk % = Σ(w × seviye) / Σ(w)
/// 3) Yarı ömrün 4,5 katından eski bildirimler yok sayılır (ağırlığı < %5).
class OccupancyCalculator {
  static const windowFactor = 4.5;

  static OccupancyStatus calculate({
    required List<Report> reports,
    required double halfLifeMin,
    required DateTime now,
  }) {
    final windowMin = halfLifeMin * windowFactor;
    double weightSum = 0;
    double weightedLevelSum = 0;
    int count = 0;
    DateTime? latest;

    for (final r in reports) {
      var ageMin = now.difference(r.createdAt).inSeconds / 60.0;
      if (ageMin < 0) ageMin = 0; // saat farkından gelecekte görünen bildirim
      if (ageMin > windowMin) continue;

      final w = pow(0.5, ageMin / halfLifeMin).toDouble();
      weightSum += w;
      weightedLevelSum += w * r.level.value;
      count++;
      if (latest == null || r.createdAt.isAfter(latest)) latest = r.createdAt;
    }

    if (count == 0) return const OccupancyStatus.noData();

    final percent = weightedLevelSum / weightSum;
    return OccupancyStatus(
      level: OccupancyLevel.fromPercent(percent),
      percent: percent,
      reportCount: count,
      weightSum: weightSum,
      lastReportAt: latest,
    );
  }
}
