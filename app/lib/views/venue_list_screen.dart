import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/occupancy.dart';
import '../viewmodels/report_viewmodel.dart';
import '../viewmodels/venue_list_viewmodel.dart';
import 'widgets/status_chip.dart';
import 'widgets/venue_card.dart';

/// MEKAN LİSTESİ (View). Sadece çizer: veriyi venueListProvider'dan alır.
class VenueListScreen extends ConsumerWidget {
  const VenueListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final itemsAsync = ref.watch(venueListProvider);

    return Scaffold(
      body: SafeArea(
        child: itemsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Veriler yüklenemedi:\n$e', textAlign: TextAlign.center),
            ),
          ),
          data: (items) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Şu an kampüste', style: text.headlineMedium),
              const SizedBox(height: 4),
              Text('Davutpaşa Kampüsü · Kartlara dokunup bildirim yapabilirsin (test)',
                  style: text.bodySmall),
              const SizedBox(height: 16),
              for (final item in items) _buildCard(context, ref, item),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, WidgetRef ref, VenueListItem item) {
    final isGroup = item.members.length > 1; // yemekhane: alt ve üst kat

    return VenueCard(
      title: item.title,
      photoAsset: item.photoAsset,
      // Tek mekanlı kartta karta dokunmak yeter; yemekhanede her satır ayrı.
      onTap: isGroup ? null : () => _showTestReportSheet(context, ref, item.members.first),
      children: [
        for (final m in item.members)
          InkWell(
            onTap: isGroup ? () => _showTestReportSheet(context, ref, m) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  if (isGroup)
                    SizedBox(
                      width: 64,
                      child: Text(m.venue.name,
                          style: const TextStyle(color: Colors.white, fontSize: 14)),
                    ),
                  StatusChip(status: m.status),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      metaText(m.status),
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

  /// GEÇİCİ test paneli: gerçek bildirim paneli (Figma ekran 3) gelene kadar.
  void _showTestReportSheet(BuildContext context, WidgetRef ref, VenueWithStatus m) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${m.venue.name} şu an nasıl? (test)',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              Row(
                children: [
                  for (final level in OccupancyLevel.values)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FilledButton(
                          onPressed: () async {
                            Navigator.pop(sheetContext);
                            await ref
                                .read(reportViewModelProvider)
                                .send(venueId: m.venue.id, level: level);
                          },
                          child: Text(level.label),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "4 bildirim · 2 dk önce · güven düşük" yazısı.
String metaText(OccupancyStatus s) {
  if (!s.hasData) return 'Son bildirim yok';
  final mins = DateTime.now().difference(s.lastReportAt!).inMinutes;
  final ago = mins < 1 ? 'az önce' : '$mins dk önce';
  final conf = s.lowConfidence ? ' · güven düşük' : '';
  return '${s.reportCount} bildirim · $ago$conf';
}
