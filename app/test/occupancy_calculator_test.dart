import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_doluluk/models/occupancy.dart';
import 'package:kampus_doluluk/models/report.dart';
import 'package:kampus_doluluk/services/occupancy_calculator.dart';

/// Rapordaki örnekleri otomatik teste çeviriyoruz. Formülü bozan bir
/// değişiklik olursa `flutter test` hemen kırmızı yanar.
void main() {
  final now = DateTime(2026, 12, 21, 12, 30);

  Report r(OccupancyLevel level, int minutesAgo) => Report(
        id: 'r$minutesAgo${level.name}',
        venueId: 'hokka',
        userId: 'u',
        level: level,
        createdAt: now.subtract(Duration(minutes: minutesAgo)),
      );

  test('Rapor örneği: 3 boş (25 dk önce) + 1 dolu (2 dk önce) → %62 Orta, güven düşük', () {
    final s = OccupancyCalculator.calculate(
      reports: [
        r(OccupancyLevel.empty, 25),
        r(OccupancyLevel.empty, 25),
        r(OccupancyLevel.empty, 25),
        r(OccupancyLevel.full, 2),
      ],
      halfLifeMin: 10,
      now: now,
    );
    expect(s.percent, closeTo(62.1, 0.2));
    expect(s.level, OccupancyLevel.moderate);
    expect(s.lowConfidence, isTrue);
  });

  test('Yeni bir "dolu" bildirimi gelince → %78 Dolu, güven normal', () {
    final s = OccupancyCalculator.calculate(
      reports: [
        r(OccupancyLevel.empty, 25),
        r(OccupancyLevel.empty, 25),
        r(OccupancyLevel.empty, 25),
        r(OccupancyLevel.full, 2),
        r(OccupancyLevel.full, 0),
      ],
      halfLifeMin: 10,
      now: now,
    );
    expect(s.percent, closeTo(77.9, 0.2));
    expect(s.level, OccupancyLevel.full);
    expect(s.lowConfidence, isFalse);
  });

  test('Hiç bildirim yoksa → veri yok', () {
    final s = OccupancyCalculator.calculate(reports: [], halfLifeMin: 10, now: now);
    expect(s.hasData, isFalse);
  });

  test('Pencereden eski bildirimler yok sayılır (kafe: 45 dk)', () {
    final s = OccupancyCalculator.calculate(
      reports: [r(OccupancyLevel.full, 50)],
      halfLifeMin: 10,
      now: now,
    );
    expect(s.hasData, isFalse);
  });
}
