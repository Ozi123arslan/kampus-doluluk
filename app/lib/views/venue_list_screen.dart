import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../models/occupancy.dart';
import '../viewmodels/report_viewmodel.dart';
import '../viewmodels/venue_list_viewmodel.dart';

/// MEKAN LİSTESİ (View). Sadece çizer: veriyi venueListProvider'dan alır.
/// Kartın görünümü bir sonraki adımda Figma'daki koyu kartla değişecek.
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
              for (final item in items) _buildItem(context, ref, item),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, WidgetRef ref, VenueListItem item) {
    final text = Theme.of(context).textTheme;
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.title, style: text.titleMedium),
            const SizedBox(height: 8),
            for (final m in item.members)
              InkWell(
                onTap: () => _showTestReportSheet(context, ref, m),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      if (item.members.length > 1)
                        SizedBox(width: 64, child: Text(m.venue.name, style: text.bodyMedium)),
                      _statusChip(m.status),
                      const SizedBox(width: 8),
                      Expanded(child: Text(metaText(m.status), style: text.bodySmall)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(OccupancyStatus s) {
    final (label, bg, fg) = switch (s.level) {
      OccupancyLevel.empty => ('Boş', AppColors.empty, Colors.white),
      OccupancyLevel.moderate => ('Orta', AppColors.moderate, AppColors.ink),
      OccupancyLevel.full => ('Dolu', AppColors.full, Colors.white),
      null => ('Veri yok', AppColors.noData, AppColors.muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 12)),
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
