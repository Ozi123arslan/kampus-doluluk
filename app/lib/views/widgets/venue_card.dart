import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';

/// Figma'daki koyu mekan kartı.
/// Üç katmandan oluşur (Stack = üst üste dizilen katmanlar):
///   1. En altta mekan fotoğrafı, kartın tamamına yayılır
///   2. Üstünde soldan sağa şeffaflaşan koyu geçiş (yazılar okunsun diye)
///   3. En üstte mekan adı ve durum satırları
class VenueCard extends StatelessWidget {
  const VenueCard({
    super.key,
    required this.title,
    required this.photoAsset,
    required this.children,
    this.onTap,
    this.isClosed = false,
  });

  final String title;
  final String photoAsset;
  final List<Widget> children; // durum satırları (yemekhanede iki satır)
  final VoidCallback? onTap; // karta dokununca ne olacak
  final bool isClosed; // kapalı mekanın kartı soluk görünür

  // Figma'daki geçişin 7 kademesi: solda tamamen koyu, sağda tamamen şeffaf.
  static const _fadeColors = [
    Color(0xFF0E1A2B), // %100 koyu
    Color(0xF20E1A2B), // %95
    Color(0xCC0E1A2B), // %80
    Color(0x8C0E1A2B), // %55
    Color(0x4D0E1A2B), // %30
    Color(0x1F0E1A2B), // %12
    Color(0x000E1A2B), // %0 (şeffaf)
  ];
  static const _fadeStops = [0.0, 0.28, 0.45, 0.6, 0.75, 0.88, 1.0];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Opacity(
        opacity: isClosed ? 0.6 : 1,
        child: Material(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias, // fotoğraf köşelerden taşmasın
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                // 1. Fotoğraf. Dosya bulunamazsa hata vermez, koyu zemin kalır.
                Positioned.fill(
                  child: Image.asset(
                    photoAsset,
                    fit: BoxFit.cover,
                    alignment: Alignment.centerRight,
                    errorBuilder: (context, error, stack) => const SizedBox.shrink(),
                  ),
                ),
                // 2. Koyu geçiş
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: _fadeColors, stops: _fadeStops),
                    ),
                  ),
                ),
                // 3. Yazılar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...children,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
