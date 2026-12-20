import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/occupancy.dart';
import '../repositories/report_repository.dart';
import 'providers.dart';

/// BİLDİRİM VIEWMODEL'İ
/// Şimdilik sadece bildirimi gönderiyor. Sonraki adımlarda kuralları
/// (doğrulanmış e-posta, mesafe, 15 dakika, açılış saati) burada kontrol edeceğiz.
class ReportViewModel {
  ReportViewModel(this._repo);
  final ReportRepository _repo;

  Future<void> send({required String venueId, required OccupancyLevel level}) {
    return _repo.addReport(
      venueId: venueId,
      userId: 'test-user', // GEÇİCİ: giriş ekranı gelince gerçek kullanıcı kimliği
      level: level,
    );
  }
}

final reportViewModelProvider =
    Provider<ReportViewModel>((ref) => ReportViewModel(ref.watch(reportRepositoryProvider)));
