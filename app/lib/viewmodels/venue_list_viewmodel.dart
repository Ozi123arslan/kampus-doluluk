import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/occupancy.dart';
import '../models/report.dart';
import '../models/venue.dart';
import '../repositories/report_repository.dart';
import '../services/occupancy_calculator.dart';
import '../services/opening_hours.dart';
import 'providers.dart';

/// Bir mekan ve hesaplanmış durumu.
class VenueWithStatus {
  const VenueWithStatus(this.venue, this.status, {required this.isClosed});
  final Venue venue;
  final OccupancyStatus status;
  final bool isClosed; // açılış saatleri dışında
}

/// Listede bir kart. Kafeler tek mekanlı, yemekhane iki satırlı (alt/üst kat).
class VenueListItem {
  const VenueListItem({required this.title, required this.photoAsset, required this.members});
  final String title;
  final String photoAsset;
  final List<VenueWithStatus> members;

  VenueType get type => members.first.venue.type;
  bool get isClosed => members.every((m) => m.isClosed);

  /// Sıralama için: kartın en boş satırının yüzdesi.
  /// Verisi olmayanlar sonda, kapalı mekanlar en sonda. Yüzde yuvarlanır: yoksa
  /// 99,9999 ile 100 farklı sayılır ve eşit kartlar sürekli yer değiştirir.
  double get sortKey {
    if (isClosed) return 2000;
    final known = members
        .where((m) => m.status.hasData)
        .map((m) => m.status.percent!.roundToDouble());
    return known.isEmpty ? 1000 : known.reduce((a, b) => a < b ? a : b);
  }
}

/// Liste ekranının ihtiyaç duyduğu her şey.
class VenueListState {
  const VenueListState({
    required this.items,
    required this.now,
    required this.isOffline,
    required this.syncedAt,
  });
  final List<VenueListItem> items;
  final DateTime now;
  final bool isOffline;
  final DateTime? syncedAt;
}

final venuesProvider = StreamProvider<List<Venue>>(
  (ref) => ref.watch(venueRepositoryProvider).watchVenues(),
);

final reportFeedProvider = StreamProvider<ReportFeed>(
  (ref) => ref.watch(reportRepositoryProvider).watchRecentReports(),
);

/// Durum hesabında "şimdi" sayılan an.
/// Çevrimdışıyken son görüşme anı kullanılır: böylece son bilinen durum
/// zaman geçtikçe "Veri yok"a dönüşmez, kaç dakika önceki olduğu yazılır.
DateTime statusTime(ReportFeed feed, DateTime now) => feed.isOffline ? (feed.syncedAt ?? now) : now;

/// Seçili filtre çipi; null = Tümü.
class VenueFilter extends Notifier<VenueType?> {
  @override
  VenueType? build() => null;

  void select(VenueType? type) => state = type;
}

final venueFilterProvider = NotifierProvider<VenueFilter, VenueType?>(VenueFilter.new);

/// MEKAN LİSTESİ VIEWMODEL'İ
/// Mekanları + bildirimleri + saati + filtreyi alır; her mekanın durumunu
/// hesaplar, yemekhane katlarını tek kartta birleştirir, en boştan en doluya
/// sıralar. Ekran sadece sonucu çizer, hiçbir hesap yapmaz.
final venueListProvider = Provider<AsyncValue<VenueListState>>((ref) {
  final venuesAsync = ref.watch(venuesProvider);
  final feedAsync = ref.watch(reportFeedProvider);
  final filter = ref.watch(venueFilterProvider);
  ref.watch(clockProvider); // her 30 saniyede yeniden hesapla

  final venues = venuesAsync.value;
  final feed = feedAsync.value;
  if (venues != null && feed != null) {
    final now = DateTime.now();
    final items = buildVenueList(venues, feed.reports, now, statusTime(feed, now));
    return AsyncValue.data(
      VenueListState(
        items: [
          for (final i in items)
            if (filter == null || i.type == filter) i,
        ],
        now: now,
        isOffline: feed.isOffline,
        syncedAt: feed.syncedAt,
      ),
    );
  }
  final failed = venuesAsync.hasError ? venuesAsync : feedAsync;
  if (failed.hasError) return AsyncValue.error(failed.error!, failed.stackTrace!);
  return const AsyncValue.loading();
});

List<VenueListItem> buildVenueList(
  List<Venue> venues,
  List<Report> reports,
  DateTime now,
  DateTime statusNow,
) {
  // 1) Her mekanın durumunu kendi bildirimleriyle hesapla.
  final withStatus = venues.map((v) {
    final own = reports.where((r) => r.venueId == v.id).toList();
    return VenueWithStatus(
      v,
      OccupancyCalculator.calculate(reports: own, halfLifeMin: v.halfLifeMin, now: statusNow),
      isClosed: !OpeningHours.isOpen(v.openingHours, now),
    );
  }).toList();

  // 2) Aynı gruptakileri (yemekhane) tek karta topla.
  final items = <VenueListItem>[];
  final groups = <String, List<VenueWithStatus>>{};
  for (final vs in withStatus) {
    final g = vs.venue.group;
    if (g == null) {
      items.add(
        VenueListItem(title: vs.venue.name, photoAsset: vs.venue.photoAsset, members: [vs]),
      );
    } else {
      groups.putIfAbsent(g, () => []).add(vs);
    }
  }
  groups.forEach((title, members) {
    members.sort((a, b) => a.venue.id.compareTo(b.venue.id)); // dining_lower, dining_upper
    items.add(
      VenueListItem(title: title, photoAsset: members.first.venue.photoAsset, members: members),
    );
  });

  // 3) En boştan en doluya sırala; eşitse ada göre (kartlar yer değiştirip durmasın).
  items.sort((a, b) {
    final byStatus = a.sortKey.compareTo(b.sortKey);
    return byStatus != 0 ? byStatus : a.title.compareTo(b.title);
  });
  return items;
}
