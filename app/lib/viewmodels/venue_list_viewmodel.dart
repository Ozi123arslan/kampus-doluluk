import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/occupancy.dart';
import '../models/report.dart';
import '../models/venue.dart';
import '../services/occupancy_calculator.dart';
import 'providers.dart';

/// Bir mekan ve hesaplanmış durumu.
class VenueWithStatus {
  const VenueWithStatus(this.venue, this.status);
  final Venue venue;
  final OccupancyStatus status;
}

/// Listede bir kart. Kafeler tek mekanlı, yemekhane iki satırlı (alt/üst kat).
class VenueListItem {
  const VenueListItem({required this.title, required this.photoAsset, required this.members});
  final String title;
  final String photoAsset;
  final List<VenueWithStatus> members;

  /// Sıralama için: kartın en boş satırının yüzdesi. Verisi olmayan en sona.
  double get sortKey {
    final known = members.where((m) => m.status.hasData).map((m) => m.status.percent!);
    return known.isEmpty ? 1000 : known.reduce((a, b) => a < b ? a : b);
  }
}

final venuesProvider =
    StreamProvider<List<Venue>>((ref) => ref.watch(venueRepositoryProvider).watchVenues());

final recentReportsProvider =
    StreamProvider<List<Report>>((ref) => ref.watch(reportRepositoryProvider).watchRecentReports());

/// MEKAN LİSTESİ VIEWMODEL'İ
/// Mekanları + bildirimleri + saati alır; her mekanın durumunu hesaplar,
/// yemekhane katlarını tek kartta birleştirir, en boştan en doluya sıralar.
/// Ekran sadece sonucu çizer, hiçbir hesap yapmaz.
final venueListProvider = Provider<AsyncValue<List<VenueListItem>>>((ref) {
  final venuesAsync = ref.watch(venuesProvider);
  final reportsAsync = ref.watch(recentReportsProvider);
  final now = ref.watch(clockProvider).maybeWhen(
        data: (_) => DateTime.now(),
        orElse: () => DateTime.now(),
      );

  return venuesAsync.when(
    loading: () => const AsyncValue.loading(),
    error: (e, st) => AsyncValue.error(e, st),
    data: (venues) => reportsAsync.when(
      loading: () => const AsyncValue.loading(),
      error: (e, st) => AsyncValue.error(e, st),
      data: (reports) => AsyncValue.data(_buildItems(venues, reports, now)),
    ),
  );
});

List<VenueListItem> _buildItems(List<Venue> venues, List<Report> reports, DateTime now) {
  // 1) Her mekanın durumunu kendi bildirimleriyle hesapla.
  final withStatus = venues.map((v) {
    final own = reports.where((r) => r.venueId == v.id).toList();
    return VenueWithStatus(
      v,
      OccupancyCalculator.calculate(reports: own, halfLifeMin: v.halfLifeMin, now: now),
    );
  }).toList();

  // 2) Aynı gruptakileri (yemekhane) tek karta topla.
  final items = <VenueListItem>[];
  final groups = <String, List<VenueWithStatus>>{};
  for (final vs in withStatus) {
    final g = vs.venue.group;
    if (g == null) {
      items.add(VenueListItem(title: vs.venue.name, photoAsset: vs.venue.photoAsset, members: [vs]));
    } else {
      groups.putIfAbsent(g, () => []).add(vs);
    }
  }
  groups.forEach((title, members) {
    members.sort((a, b) => a.venue.id.compareTo(b.venue.id)); // dining_lower, dining_upper
    items.add(VenueListItem(title: title, photoAsset: members.first.venue.photoAsset, members: members));
  });

  // 3) En boştan en doluya sırala.
  items.sort((a, b) => a.sortKey.compareTo(b.sortKey));
  return items;
}
