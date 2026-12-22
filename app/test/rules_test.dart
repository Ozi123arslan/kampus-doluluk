import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_doluluk/core/config.dart';
import 'package:kampus_doluluk/core/format.dart';
import 'package:kampus_doluluk/data/seed_venues.dart';
import 'package:kampus_doluluk/models/occupancy.dart';
import 'package:kampus_doluluk/models/report.dart';
import 'package:kampus_doluluk/models/weather.dart';
import 'package:kampus_doluluk/services/opening_hours.dart';
import 'package:kampus_doluluk/viewmodels/venue_list_viewmodel.dart';

void main() {
  const dining = ['11:30-14:30', '17:00-19:15'];
  DateTime at(int h, int m) => DateTime(2026, 12, 23, h, m);

  Report report(String venue, OccupancyLevel level, DateTime time) =>
      Report(id: '$venue$time', venueId: venue, userId: 'u', level: level, createdAt: time);

  test('Yemekhane saatleri: başlangıç dahil, bitiş hariç', () {
    expect(OpeningHours.isOpen(dining, at(11, 29)), isFalse);
    expect(OpeningHours.isOpen(dining, at(11, 30)), isTrue);
    expect(OpeningHours.isOpen(dining, at(14, 30)), isFalse);
    expect(OpeningHours.isOpen(dining, at(19, 14)), isTrue);
    expect(OpeningHours.isOpen(const [], at(3, 0)), isTrue);
  });

  test('Sonraki açılış yazısı', () {
    expect(OpeningHours.nextOpening(dining, at(9, 0)), 'Açılış: bugün 11:30');
    expect(OpeningHours.nextOpening(dining, at(15, 0)), 'Açılış: bugün 17:00');
    expect(OpeningHours.nextOpening(dining, at(20, 15)), 'Açılış: yarın 11:30');
  });

  test('Liste: en boştan en doluya, sonra veri yok, en sonda kapalı', () {
    final now = at(15, 0); // yemekhane kapalı
    final items = buildVenueList(
      seedVenues,
      [
        report('hokka', OccupancyLevel.full, now),
        report('gym', OccupancyLevel.empty, now),
        report('buyuk_ev', OccupancyLevel.moderate, now),
        report('dining_lower', OccupancyLevel.empty, now),
      ],
      now,
      now,
    );
    expect(items.length, 7); // yemekhane tek kart
    expect(items.take(3).map((i) => i.title), ['YTÜ Spor Salonu', 'Büyük Ev Cafe', 'Hokka Cafe']);
    expect(items.last.title, 'YTÜ Yemekhane');
    expect(items.last.isClosed, isTrue);
    expect(items.last.members.map((m) => m.venue.name), ['Alt kat', 'Üst kat']);
  });

  test('Yüzdesi eşit kartlar zaman geçtikçe yer değiştirmez', () {
    final start = at(12, 0);
    final reports = [
      report('gym', OccupancyLevel.full, start),
      report('buyuk_ev', OccupancyLevel.full, start.subtract(const Duration(minutes: 5))),
    ];
    for (var sec = 0; sec < 1800; sec += 30) {
      final now = start.add(Duration(seconds: sec));
      final titles = buildVenueList(seedVenues, reports, now, now).map((i) => i.title).toList();
      expect(titles.take(2), ['Büyük Ev Cafe', 'YTÜ Spor Salonu']);
    }
  });

  test('Çevrimdışı: durum son görüşme anına göre hesaplanır, kaybolmaz', () {
    final synced = at(12, 0);
    final now = at(15, 0); // 3 saat sonra
    final reports = [report('hokka', OccupancyLevel.full, synced)];
    VenueWithStatus hokka(DateTime statusNow) => buildVenueList(
      seedVenues,
      reports,
      now,
      statusNow,
    ).firstWhere((i) => i.title == 'Hokka Cafe').members.first;
    expect(hokka(synced).status.level, OccupancyLevel.full);
    expect(hokka(now).status.hasData, isFalse);
  });

  test('Okul e-postası kontrolü', () {
    expect(AppConfig.isSchoolEmail('Ayse.Yilmaz@std.yildiz.edu.tr '), isTrue);
    expect(AppConfig.isSchoolEmail('@std.yildiz.edu.tr'), isFalse);
    expect(AppConfig.isSchoolEmail('ayse@gmail.com'), isFalse);
    expect(AppConfig.schoolEmailError('ayse@std.yil'), isNull); // yazmaya devam ediyor
    expect(AppConfig.schoolEmailError('ayse@gmail.com'), isNotNull);
  });

  test('Hava durumu: JSON ve WMO kodları', () {
    Weather w(int code) => Weather.fromJson({
      'current': {'temperature_2m': 14, 'weather_code': code},
    });
    expect(w(0).kind, WeatherKind.clear);
    expect(w(3).kind, WeatherKind.cloudy);
    expect(w(48).kind, WeatherKind.fog);
    expect(w(61).kind, WeatherKind.rain);
    expect(w(75).kind, WeatherKind.snow);
    expect(w(81).kind, WeatherKind.rain);
    expect(w(95).kind, WeatherKind.storm);
    expect(w(61).outdoorNotRecommended, isTrue);
    expect(w(2).outdoorNotRecommended, isFalse);
  });

  test('Bildirim Hive için JSON olup geri gelince aynı kalır', () {
    final r = report('hokka', OccupancyLevel.moderate, at(12, 5));
    final back = Report.fromJson(r.toJson());
    expect(back.level, r.level);
    expect(back.createdAt, r.createdAt);
    expect(back.venueId, r.venueId);
  });

  test('Yazı biçimleri', () {
    expect(timeAgo(at(12, 0), at(12, 0)), 'az önce');
    expect(timeAgo(at(12, 0), at(12, 12)), '12 dk önce');
    expect(timeAgo(at(12, 0), at(15, 0)), '3 sa önce');
    expect(countdown(const Duration(minutes: 14, seconds: 9)), '14:09');
  });
}
