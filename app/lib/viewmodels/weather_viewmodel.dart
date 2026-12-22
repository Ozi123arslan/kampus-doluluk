import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/weather.dart';
import 'providers.dart';

/// Kampüsün havası. 15 dakikada bir yenilenir; alınamazsa null olur
/// ve ekranda hava şeridi hiç gösterilmez (1 dakika sonra tekrar denenir).
final weatherProvider = FutureProvider<Weather?>((ref) async {
  Weather? weather;
  try {
    weather = await ref.watch(weatherServiceProvider).fetchCurrent();
  } catch (_) {
    weather = null;
  }
  final timer = Timer(Duration(minutes: weather == null ? 1 : 15), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return weather;
});
