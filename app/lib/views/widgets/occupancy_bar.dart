import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../models/occupancy.dart';

/// Hareketli doluluk çubuğu. Yeni bildirim gelince eski yüzdeden yenisine
/// 0,8 saniyede kayar, rengi de yeşil → turuncu → kırmızı arasında yumuşar.
class OccupancyBar extends StatelessWidget {
  const OccupancyBar({super.key, required this.percent, required this.level});

  final double percent; // 0–100
  final OccupancyLevel? level; // null: veri yok

  @override
  Widget build(BuildContext context) {
    final color = switch (level) {
      OccupancyLevel.empty => AppColors.empty,
      OccupancyLevel.moderate => AppColors.moderate,
      OccupancyLevel.full => AppColors.full,
      null => AppColors.noData,
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 12,
        color: AppColors.noData,
        alignment: Alignment.centerLeft,
        // TweenAnimationBuilder: `end` değişince eski değerden yenisine
        // giden bütün ara değerleri üretir ve her karede builder'ı çağırır.
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: percent / 100),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => FractionallySizedBox(
            widthFactor: value.clamp(0.0, 1.0),
            heightFactor: 1,
            child: child,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 800),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
          ),
        ),
      ),
    );
  }
}
