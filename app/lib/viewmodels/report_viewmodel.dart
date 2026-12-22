import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart' show Position;

import '../core/config.dart';
import '../models/occupancy.dart';
import '../repositories/report_repository.dart';
import '../services/location_service.dart';
import 'auth_viewmodel.dart';
import 'providers.dart';
import 'settings_viewmodel.dart';
import 'venue_detail_viewmodel.dart';
import 'venue_list_viewmodel.dart';

/// Kullanıcı şu an bu mekana bildirim yapabilir mi, yapamıyorsa neden?
/// `sealed`: olası bütün durumlar bu dosyada; ekran hepsini ele almak zorunda.
sealed class ReportGate {
  const ReportGate();
}

class GateLoading extends ReportGate {
  const GateLoading();
}

class GateOffline extends ReportGate {
  const GateOffline();
}

class GateClosed extends ReportGate {
  const GateClosed();
}

class GateSignedOut extends ReportGate {
  const GateSignedOut();
}

class GateUnverified extends ReportGate {
  const GateUnverified();
}

class GateCooldown extends ReportGate {
  const GateCooldown(this.remaining);
  final Duration remaining;
}

class GateLocating extends ReportGate {
  const GateLocating();
}

class GateLocationError extends ReportGate {
  const GateLocationError(this.message);
  final String message;
}

class GateTooFar extends ReportGate {
  const GateTooFar(this.distanceM, this.radiusM);
  final double distanceM;
  final double radiusM;
}

class GateReady extends ReportGate {
  const GateReady({this.distanceM}); // null: demo modu, konuma bakılmadı
  final double? distanceM;
}

/// Telefonun canlı konumu. `autoDispose`: detay ekranı kapanınca GPS de durur.
/// `retry: null`: izin reddedilince kendiliğinden tekrar tekrar sorma.
final positionProvider = StreamProvider.autoDispose<Position>(
  (ref) => ref.watch(locationServiceProvider).watchPosition(),
  retry: (count, error) => null,
);

/// Kuralları sırayla kontrol eder; ilk takılan kuralı döndürür.
/// Konuma en son bakılır, yani izin penceresi sadece gerçekten gerekince çıkar.
final reportGateProvider = Provider.autoDispose.family<ReportGate, String>((ref, venueId) {
  final detail = ref.watch(venueDetailProvider(venueId));
  if (detail == null) return const GateLoading();

  // 1) İnternet ve açılış saati
  if (detail.isOffline) return const GateOffline();
  if (detail.isClosed) return const GateClosed();

  // 2) Giriş ve e-posta doğrulaması
  final userAsync = ref.watch(currentUserProvider);
  if (userAsync.isLoading && !userAsync.hasValue) return const GateLoading();
  final user = userAsync.value;
  if (user == null) return const GateSignedOut();
  if (!user.isVerified) return const GateUnverified();

  // 3) 15 dakika kuralı: bu kullanıcının bu mekana son bildirimi
  final reports = ref.watch(reportFeedProvider).value?.reports ?? const [];
  final mine = reports.where((r) => r.venueId == venueId && r.userId == user.id);
  if (mine.isNotEmpty) {
    final last = mine.map((r) => r.createdAt).reduce((a, b) => a.isAfter(b) ? a : b);
    final remaining = last.add(AppConfig.reportCooldown).difference(DateTime.now());
    if (remaining > Duration.zero) {
      ref.watch(secondsProvider); // geri sayım için her saniye yeniden hesapla
      return GateCooldown(remaining);
    }
  }

  // 4) Mesafe (demo modunda atlanır)
  if (ref.watch(demoModeProvider)) return const GateReady();
  final positionAsync = ref.watch(positionProvider);
  final error = positionAsync.error;
  if (error != null) {
    return GateLocationError(
      error is LocationException ? error.message : 'Konum alınamadı. Tekrar dene.',
    );
  }
  final position = positionAsync.value;
  if (position == null) return const GateLocating();
  final venue = detail.venue;
  final distance = ref
      .watch(locationServiceProvider)
      .distanceMeters(position.latitude, position.longitude, venue.lat, venue.lng);
  return distance <= venue.radiusM
      ? GateReady(distanceM: distance)
      : GateTooFar(distance, venue.radiusM);
});

/// BİLDİRİM VIEWMODEL'İ. `state`: şu an gönderiliyor mu?
class ReportViewModel extends Notifier<bool> {
  @override
  bool build() => false;

  /// Başarılıysa null, değilse kullanıcıya gösterilecek mesajı döndürür.
  Future<String?> send({required String venueId, required OccupancyLevel level}) async {
    if (state) return null; // çift dokunma
    final user = ref.read(currentUserProvider).value;
    final gate = ref.read(reportGateProvider(venueId));
    if (user == null || gate is! GateReady) return 'Şu an bildirim yapılamıyor.';

    state = true;
    try {
      await ref
          .read(reportRepositoryProvider)
          .addReport(venueId: venueId, userId: user.id, level: level);
      return null;
    } on AlreadyReportedException {
      return 'Bu mekana az önce bildirim yaptın.';
    } on TimeoutException {
      return 'Sunucuya ulaşılamadı. İnternetini kontrol et.';
    } on FirebaseException catch (e) {
      return e.code == 'permission-denied'
          ? 'Bu bildirime izin verilmedi. Biraz bekleyip tekrar dene.'
          : 'Bildirim gönderilemedi. İnternetini kontrol et.';
    } catch (_) {
      return 'Bildirim gönderilemedi. Tekrar dene.';
    } finally {
      state = false;
    }
  }
}

final reportViewModelProvider = NotifierProvider<ReportViewModel, bool>(ReportViewModel.new);
