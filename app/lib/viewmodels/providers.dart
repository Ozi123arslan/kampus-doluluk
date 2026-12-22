import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/local_cache.dart';
import '../repositories/auth_repository.dart';
import '../repositories/report_repository.dart';
import '../repositories/venue_repository.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';

/// Riverpod "provider"ları: uygulamanın parçalarını birbirine bağlayan kablolar.
/// Bir ekran ya da ViewModel bir şeye ihtiyaç duyunca ref.watch(...) ile ister.

final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

/// Hive kutusu main() içinde açılıyor; hazır nesne oradan veriliyor (override).
final localCacheProvider = Provider<LocalCache>(
  (ref) => throw UnimplementedError('main() içinde verilir'),
);

final venueRepositoryProvider = Provider<VenueRepository>(
  (ref) => VenueRepository(ref.watch(firestoreProvider), ref.watch(localCacheProvider)),
);

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => ReportRepository(ref.watch(firestoreProvider), ref.watch(localCacheProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(FirebaseAuth.instance),
);

final locationServiceProvider = Provider<LocationService>((ref) => LocationService());

final weatherServiceProvider = Provider<WeatherService>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return WeatherService(client);
});

/// 30 saniyede bir "tık" atan saat. Hiç yeni bildirim gelmese bile
/// eski bildirimlerin ağırlığı zamanla düştüğü için durumlar güncellenir.
final clockProvider = StreamProvider<DateTime>(
  (ref) => Stream.periodic(const Duration(seconds: 30), (_) => DateTime.now()),
);

/// Saniyelik saat: sadece "Tekrar bildirim: 14:59" geri sayımı sürerken çalışır.
final secondsProvider = StreamProvider.autoDispose<DateTime>(
  (ref) => Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now()),
);
