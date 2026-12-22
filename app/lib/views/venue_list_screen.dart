import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/venue.dart';
import '../services/opening_hours.dart';
import '../viewmodels/venue_list_viewmodel.dart';
import '../viewmodels/weather_viewmodel.dart';
import 'venue_detail_screen.dart';
import 'widgets/info_banner.dart';
import 'widgets/status_chip.dart';
import 'widgets/venue_card.dart';

/// MEKAN LİSTESİ (View). Sadece çizer: veriyi venueListProvider'dan alır.
class VenueListScreen extends ConsumerWidget {
  const VenueListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(venueListProvider);

    return SafeArea(
      child: listAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Mekanlar yüklenemedi.'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    ref.invalidate(venuesProvider);
                    ref.invalidate(reportFeedProvider);
                  },
                  child: const Text('Tekrar dene'),
                ),
              ],
            ),
          ),
        ),
        data: (state) => _buildList(context, ref, state),
      ),
    );
  }

  Widget _buildList(BuildContext context, WidgetRef ref, VenueListState state) {
    final text = Theme.of(context).textTheme;
    final weather = ref.watch(weatherProvider).value;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 8),
        Text('Şu an kampüste', style: text.headlineMedium),
        const SizedBox(height: 4),
        Text('Davutpaşa Kampüsü', style: text.bodySmall),
        const SizedBox(height: 16),
        if (state.isOffline)
          InfoBanner.offline(
            text: state.syncedAt == null
                ? 'Çevrimdışısın · Henüz kayıtlı bilgi yok'
                : 'Çevrimdışısın · Son güncelleme: ${timeAgo(state.syncedAt!, state.now)}',
          )
        else if (weather != null)
          WeatherBanner(weather: weather),
        const _FilterChips(),
        const SizedBox(height: 16),
        for (final item in state.items) _buildCard(context, item, state),
      ],
    );
  }

  Widget _buildCard(BuildContext context, VenueListItem item, VenueListState state) {
    final isGroup = item.members.length > 1; // yemekhane: alt ve üst kat
    final hours = item.members.first.venue.openingHours;

    return VenueCard(
      key: ValueKey(item.title),
      title: item.title,
      photoAsset: item.photoAsset,
      isClosed: item.isClosed,
      // Tek mekanlı kartta karta dokunmak yeter; yemekhanede her satır ayrı.
      onTap: isGroup ? null : () => _openDetail(context, item.members.first),
      children: [
        if (item.isClosed)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              OpeningHours.nextOpening(hours, state.now),
              style: const TextStyle(color: Color(0xFFC9D3E3), fontSize: 12),
            ),
          ),
        for (final m in item.members)
          InkWell(
            onTap: isGroup ? () => _openDetail(context, m) : null,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: isGroup ? 7 : 3),
              child: Row(
                children: [
                  if (isGroup)
                    SizedBox(
                      width: 64,
                      child: Text(
                        m.venue.name,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ),
                  StatusChip(status: m.status, isClosed: m.isClosed),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      m.isClosed ? '' : statusMeta(m.status, state.now, isOffline: state.isOffline),
                      style: const TextStyle(color: Color(0xFFC9D3E3), fontSize: 12),
                    ),
                  ),
                  if (isGroup) const Icon(Icons.chevron_right, color: Colors.white70, size: 18),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _openDetail(BuildContext context, VenueWithStatus m) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VenueDetailScreen(venueId: m.venue.id)),
    );
  }
}

/// Tümü | Kafe | Yemekhane | Spor
class _FilterChips extends ConsumerWidget {
  const _FilterChips();

  static const _options = <(String, VenueType?)>[
    ('Tümü', null),
    ('Kafe', VenueType.cafe),
    ('Yemekhane', VenueType.dining),
    ('Spor', VenueType.gym),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(venueFilterProvider);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (label, type) in _options)
          ChoiceChip(
            label: Text(label),
            selected: selected == type,
            showCheckmark: false,
            selectedColor: AppColors.ink,
            backgroundColor: Colors.white,
            side: BorderSide(color: selected == type ? AppColors.ink : AppColors.line),
            shape: const StadiumBorder(),
            labelStyle: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected == type ? Colors.white : AppColors.ink,
            ),
            onSelected: (_) => ref.read(venueFilterProvider.notifier).select(type),
          ),
      ],
    );
  }
}
