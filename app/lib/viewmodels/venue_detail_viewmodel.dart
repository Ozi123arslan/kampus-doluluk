import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/occupancy.dart';
import '../models/venue.dart';
import '../services/occupancy_calculator.dart';
import '../services/opening_hours.dart';
import 'providers.dart';
import 'venue_list_viewmodel.dart';

/// Detay ekranının ihtiyaç duyduğu her şey.
class VenueDetailState {
  const VenueDetailState({
    required this.venue,
    required this.status,
    required this.counts,
    required this.windowMin,
    required this.isClosed,
    required this.now,
    required this.isOffline,
    required this.syncedAt,
  });

  final Venue venue;
  final OccupancyStatus status;
  final Map<OccupancyLevel, int> counts; // "3 Boş · 0 Orta · 1 Dolu"
  final int windowMin; // yemekhane 30, kafe 45, spor salonu 90
  final bool isClosed;
  final DateTime now;
  final bool isOffline;
  final DateTime? syncedAt;

  /// "YTÜ Yemekhane · Alt kat" ya da "Hokka Cafe".
  String get title => venue.group == null ? venue.name : '${venue.group} · ${venue.name}';
}

/// MEKAN DETAYI VIEWMODEL'İ. `family`: her mekan kimliği için ayrı çalışır.
final venueDetailProvider = Provider.family<VenueDetailState?, String>((ref, venueId) {
  final venues = ref.watch(venuesProvider).value;
  final feed = ref.watch(reportFeedProvider).value;
  ref.watch(clockProvider);
  if (venues == null || feed == null) return null;

  final matches = venues.where((v) => v.id == venueId);
  if (matches.isEmpty) return null;
  final venue = matches.first;

  final now = DateTime.now();
  final at = statusTime(feed, now);
  final windowMin = (venue.halfLifeMin * OccupancyCalculator.windowFactor).round();
  final own = feed.reports.where((r) => r.venueId == venueId).toList();
  final inWindow = own.where((r) => at.difference(r.createdAt).inSeconds <= windowMin * 60);

  return VenueDetailState(
    venue: venue,
    status: OccupancyCalculator.calculate(reports: own, halfLifeMin: venue.halfLifeMin, now: at),
    counts: {
      for (final level in OccupancyLevel.values)
        level: inWindow.where((r) => r.level == level).length,
    },
    windowMin: windowMin,
    isClosed: !OpeningHours.isOpen(venue.openingHours, now),
    now: now,
    isOffline: feed.isOffline,
    syncedAt: feed.syncedAt,
  );
});
