import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/seed_venues.dart';

/// GEÇİCİ ana ekran: Uygulamanın açıldığını, Firebase'in bağlandığını ve
/// mekanların okunduğunu görmek için. Bir sonraki adımda Figma'daki
/// koyu kartlarla ve canlı doluluk verisiyle değiştirilecek.
class VenueListScreen extends StatelessWidget {
  const VenueListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Şu an kampüste', style: text.headlineMedium),
            const SizedBox(height: 4),
            Text('Davutpaşa Kampüsü', style: text.bodySmall),
            const SizedBox(height: 16),
            for (final v in seedVenues)
              Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppColors.line),
                ),
                child: ListTile(
                  title: Text(v.group == null ? v.name : '${v.group} · ${v.name}',
                      style: text.titleMedium),
                  subtitle: Text('Yarı ömür: ${v.halfLifeMin.toStringAsFixed(0)} dk'),
                  trailing: const Chip(
                    label: Text('Veri yok'),
                    backgroundColor: AppColors.noData,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
