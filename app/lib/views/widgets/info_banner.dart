import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../models/weather.dart';

/// Simge + yazıdan oluşan renkli bilgi kutusu.
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.icon,
    required this.text,
    required this.background,
    required this.foreground,
  });

  /// Sarı "Çevrimdışısın" kutusu.
  const InfoBanner.offline({super.key, required this.text})
    : icon = Icons.wifi_off,
      background = AppColors.warningSoft,
      foreground = AppColors.warningInk;

  /// Yeşil "Teşekkürler!" kutusu.
  const InfoBanner.success({super.key, required this.text})
    : icon = Icons.check,
      background = AppColors.successSoft,
      foreground = AppColors.successInk;

  final IconData icon;
  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Icon(icon, color: foreground, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: foreground, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hava şeridi: "14°C · Yağmurlu · Açık alanlı mekanlar şu an önerilmiyor".
class WeatherBanner extends StatelessWidget {
  const WeatherBanner({super.key, required this.weather});

  final Weather weather;

  @override
  Widget build(BuildContext context) {
    final icon = switch (weather.kind) {
      WeatherKind.clear => Icons.wb_sunny_outlined,
      WeatherKind.cloudy => Icons.cloud_outlined,
      WeatherKind.fog => Icons.foggy,
      WeatherKind.rain => Icons.umbrella_outlined,
      WeatherKind.snow => Icons.ac_unit,
      WeatherKind.storm => Icons.thunderstorm_outlined,
    };
    final advice = weather.outdoorNotRecommended ? ' · Açık alanlı mekanlar şu an önerilmiyor' : '';
    return InfoBanner(
      icon: icon,
      text: '${weather.temperature.round()}°C · ${weather.kind.label}$advice',
      background: AppColors.accentSoft,
      foreground: AppColors.ink,
    );
  }
}
