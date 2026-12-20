/// Bir kullanıcının seçebileceği üç seviye.
/// Her seviyenin formülde kullanılan sayısal bir değeri var (0 / 50 / 100).
enum OccupancyLevel {
  empty(0, 'Boş'),
  moderate(50, 'Orta'),
  full(100, 'Dolu');

  const OccupancyLevel(this.value, this.label);
  final int value;
  final String label;

  static OccupancyLevel fromValue(int value) =>
      OccupancyLevel.values.firstWhere((l) => l.value == value,
          orElse: () => OccupancyLevel.moderate);

  /// Yüzdeyi etikete çevirir: %0–35 Boş, %35–65 Orta, %65–100 Dolu.
  static OccupancyLevel fromPercent(double percent) {
    if (percent < 35) return OccupancyLevel.empty;
    if (percent < 65) return OccupancyLevel.moderate;
    return OccupancyLevel.full;
  }
}

/// Bir mekanın hesaplanmış anlık durumu. Veritabanında saklanmaz,
/// son bildirimlerden her seferinde yeniden hesaplanır.
class OccupancyStatus {
  const OccupancyStatus({
    required this.level,
    required this.percent,
    required this.reportCount,
    required this.weightSum,
    required this.lastReportAt,
  });

  /// Son pencerede hiç bildirim yoksa.
  const OccupancyStatus.noData()
      : level = null,
        percent = null,
        reportCount = 0,
        weightSum = 0,
        lastReportAt = null;

  final OccupancyLevel? level; // null = veri yok
  final double? percent;
  final int reportCount;
  final double weightSum; // "kaç taze bildirime eşdeğer veri var"
  final DateTime? lastReportAt;

  static const lowConfidenceThreshold = 1.5;

  bool get hasData => level != null;
  bool get lowConfidence => hasData && weightSum < lowConfidenceThreshold;
}
