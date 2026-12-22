import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config.dart';
import '../models/weather.dart';

/// Open-Meteo API'sinden (ücretsiz, anahtar istemez) kampüsün anlık havasını alır.
class WeatherService {
  WeatherService(this._client);
  final http.Client _client;

  Future<Weather> fetchCurrent() async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '${AppConfig.campusLat}',
      'longitude': '${AppConfig.campusLng}',
      'current': 'temperature_2m,weather_code',
    });
    final response = await _client.get(uri).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('Hava durumu alınamadı (${response.statusCode})');
    }
    return Weather.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
