import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../models/occupancy.dart';

/// Durum etiketi: Boş (yeşil) · Orta (turuncu) · Dolu (kırmızı) · Veri yok (gri).
/// Figma'daki "Durum Etiketi" bileşeninin koddaki karşılığı.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final OccupancyStatus status;

  @override
  Widget build(BuildContext context) {
    // Seviyeye göre yazı, arka plan rengi ve yazı rengi seçiyoruz.
    final (label, background, foreground) = switch (status.level) {
      OccupancyLevel.empty => ('Boş', AppColors.empty, Colors.white),
      OccupancyLevel.moderate => ('Orta', AppColors.moderate, AppColors.ink),
      OccupancyLevel.full => ('Dolu', AppColors.full, Colors.white),
      null => ('Veri yok', AppColors.noData, AppColors.muted),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999), // tam yuvarlak kenar
      ),
      child: Text(
        label,
        style: TextStyle(color: foreground, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}
