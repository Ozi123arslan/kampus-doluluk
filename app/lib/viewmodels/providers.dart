import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/report_repository.dart';
import '../repositories/venue_repository.dart';

/// Riverpod "provider"ları: uygulamanın parçalarını birbirine bağlayan kablolar.
/// Bir ekran ya da ViewModel bir şeye ihtiyaç duyunca ref.watch(...) ile ister.

final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final venueRepositoryProvider =
    Provider<VenueRepository>((ref) => VenueRepository(ref.watch(firestoreProvider)));

final reportRepositoryProvider =
    Provider<ReportRepository>((ref) => ReportRepository(ref.watch(firestoreProvider)));

/// 30 saniyede bir "tık" atan saat. Hiç yeni bildirim gelmese bile
/// eski bildirimlerin ağırlığı zamanla düştüğü için durumlar güncellenir.
final clockProvider = StreamProvider<DateTime>(
  (ref) => Stream.periodic(const Duration(seconds: 30), (_) => DateTime.now()),
);
