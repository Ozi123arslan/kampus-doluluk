enum WeatherKind {
  clear('Açık'),
  cloudy('Bulutlu'),
  fog('Sisli'),
  rain('Yağmurlu'),
  snow('Karlı'),
  storm('Fırtınalı');

  const WeatherKind(this.label);
  final String label;
}

/// Open-Meteo'dan gelen anlık hava.
class Weather {
  const Weather({required this.temperature, required this.code});

  final double temperature;
  final int code; // WMO hava kodu

  /// API'nin JSON cevabını Dart nesnesine çevirir:
  /// { "current": { "temperature_2m": 14.2, "weather_code": 61 } }
  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return Weather(
      temperature: (current['temperature_2m'] as num).toDouble(),
      code: (current['weather_code'] as num).toInt(),
    );
  }

  WeatherKind get kind => switch (code) {
    0 => WeatherKind.clear,
    45 || 48 => WeatherKind.fog,
    >= 71 && <= 77 || 85 || 86 => WeatherKind.snow,
    >= 51 && <= 67 || >= 80 && <= 82 => WeatherKind.rain,
    >= 95 => WeatherKind.storm,
    _ => WeatherKind.cloudy,
  };

  bool get outdoorNotRecommended =>
      kind == WeatherKind.rain || kind == WeatherKind.snow || kind == WeatherKind.storm;
}
