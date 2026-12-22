import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../models/occupancy.dart';

/// Durum etiketi: Boş (yeşil) · Orta (turuncu) · Dolu (kırmızı) ·
/// Veri yok (açık gri) · Kapalı (koyu gri). Durum değişince renk yumuşakça geçer.
/// Figma'daki "Durum Etiketi" bileşeninin koddaki karşılığı.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.isClosed = false});

  final OccupancyStatus status;
  final bool isClosed;

  @override
  Widget build(BuildContext context) {
    // Seviyeye göre yazı, arka plan rengi ve yazı rengi seçiyoruz.
    final (label, background, foreground) = switch (status.level) {
      _ when isClosed => ('Kapalı', AppColors.closed, Colors.white),
      OccupancyLevel.empty => ('Boş', AppColors.empty, Colors.white),
      OccupancyLevel.moderate => ('Orta', AppColors.moderate, AppColors.ink),
      OccupancyLevel.full => ('Dolu', AppColors.full, Colors.white),
      null => ('Veri yok', AppColors.noData, AppColors.muted),
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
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
