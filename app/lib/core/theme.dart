import 'package:material_ui/material_ui.dart';

/// Figma'daki renkler. Bütün ekranlar renkleri buradan alır,
/// böylece bir rengi değiştirmek için tek bir yeri düzenlemek yeter.
class AppColors {
  static const ink = Color(0xFF10233F); // ana yazı rengi (lacivert)
  static const muted = Color(0xFF4A5C75); // ikincil yazılar
  static const line = Color(0xFFD6DFEA); // kenarlıklar
  static const background = Color(0xFFF3F6FA); // ekran arka planı
  static const accent = Color(0xFF1F5FBF); // butonlar
  static const accentSoft = Color(0xFFDCEAFE);
  static const cardDark = Color(0xFF0E1A2B); // koyu mekan kartı

  // Doluluk durumları
  static const empty = Color(0xFF2ECC71); // Boş: yeşil
  static const moderate = Color(0xFFF39C12); // Orta: turuncu
  static const full = Color(0xFFE74C3C); // Dolu: kırmızı
  static const noData = Color(0xFFE4E9F0); // Veri yok: açık gri
  static const closed = Color(0xFF5B6475); // Kapalı: koyu gri

  // Bilgi kutuları
  static const successSoft = Color(0xFFDDF3E4);
  static const successInk = Color(0xFF1E6B3C);
  static const warningSoft = Color(0xFFFDF0D5);
  static const warningInk = Color(0xFF8A5300);
  static const danger = Color(0xFFC62828);
  static const disabled = Color(0xFFC3CCD8);
}

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      primary: AppColors.accent,
      surface: AppColors.background,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      elevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        disabledBackgroundColor: AppColors.disabled,
        disabledForegroundColor: Colors.white,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        backgroundColor: Colors.white,
        side: const BorderSide(color: AppColors.accent),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.ink),
      titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.ink),
      bodyMedium: TextStyle(fontSize: 14, color: AppColors.ink),
      bodySmall: TextStyle(fontSize: 12, color: AppColors.muted),
    ),
  );
}
