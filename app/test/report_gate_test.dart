import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_doluluk/models/app_user.dart';
import 'package:kampus_doluluk/models/occupancy.dart';
import 'package:kampus_doluluk/models/report.dart';
import 'package:kampus_doluluk/models/venue.dart';
import 'package:kampus_doluluk/repositories/report_repository.dart';
import 'package:kampus_doluluk/services/location_service.dart';
import 'package:kampus_doluluk/viewmodels/auth_viewmodel.dart';
import 'package:kampus_doluluk/viewmodels/report_viewmodel.dart';
import 'package:kampus_doluluk/viewmodels/settings_viewmodel.dart';
import 'package:kampus_doluluk/viewmodels/venue_list_viewmodel.dart';

class _FixedDemoMode extends SettingsViewModel {
  _FixedDemoMode(this.value);
  final bool value;
  @override
  bool build() => value;
}

/// "Buradayım, bildir" butonunun kuralları doğru sırada mı çalışıyor?
void main() {
  const cafe = Venue(
    id: 'cafe',
    name: 'Cafe',
    type: VenueType.cafe,
    photoAsset: '',
    lat: 41,
    lng: 28,
    halfLifeMin: 10,
  );
  const alwaysClosed = Venue(
    id: 'cafe',
    name: 'Cafe',
    type: VenueType.cafe,
    photoAsset: '',
    lat: 41,
    lng: 28,
    halfLifeMin: 10,
    openingHours: ['00:00-00:00'],
  );
  const verified = AppUser(
    id: 'u1',
    name: 'Ayşe Yılmaz',
    email: 'a@std.yildiz.edu.tr',
    isVerified: true,
  );
  const unverified = AppUser(
    id: 'u1',
    name: 'Ayşe Yılmaz',
    email: 'a@std.yildiz.edu.tr',
    isVerified: false,
  );

  Future<ReportGate> gate({
    Venue venue = cafe,
    AppUser? user = verified,
    bool isOffline = false,
    bool demo = true,
    Duration? myLastReport,
    Duration? othersLastReport,
  }) async {
    final now = DateTime.now();
    Report r(String userId, Duration ago) => Report(
      id: userId,
      venueId: 'cafe',
      userId: userId,
      level: OccupancyLevel.full,
      createdAt: now.subtract(ago),
    );
    final container = ProviderContainer(
      overrides: [
        venuesProvider.overrideWith((ref) => Stream.value([venue])),
        reportFeedProvider.overrideWith(
          (ref) => Stream.value(
            ReportFeed(
              reports: [
                if (myLastReport != null) r('u1', myLastReport),
                if (othersLastReport != null) r('u2', othersLastReport),
              ],
              syncedAt: now,
              isOffline: isOffline,
            ),
          ),
        ),
        currentUserProvider.overrideWith((ref) => Stream.value(user)),
        demoModeProvider.overrideWith(() => _FixedDemoMode(demo)),
        positionProvider.overrideWith(
          (ref) => Stream.error(const LocationException('Konum kapalı')),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(reportGateProvider('cafe'), (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return container.read(reportGateProvider('cafe'));
  }

  test('Her şey uygunsa bildirim yapılabilir', () async => expect(await gate(), isA<GateReady>()));
  test('Çevrimdışı', () async => expect(await gate(isOffline: true), isA<GateOffline>()));
  test('Kapalı mekan', () async => expect(await gate(venue: alwaysClosed), isA<GateClosed>()));
  test('Giriş yok', () async => expect(await gate(user: null), isA<GateSignedOut>()));
  test(
    'E-posta doğrulanmamış',
    () async => expect(await gate(user: unverified), isA<GateUnverified>()),
  );

  test('15 dakika kuralı: 5 dk önce bildirdiyse ~10 dk bekler', () async {
    final g = await gate(myLastReport: const Duration(minutes: 5));
    expect(g, isA<GateCooldown>());
    expect((g as GateCooldown).remaining.inMinutes, inInclusiveRange(9, 10));
  });
  test('16 dk geçtiyse tekrar bildirebilir', () async {
    expect(await gate(myLastReport: const Duration(minutes: 16)), isA<GateReady>());
  });
  test('Başkasının bildirimi beni engellemez', () async {
    expect(await gate(othersLastReport: const Duration(minutes: 1)), isA<GateReady>());
  });
  test('Demo modu kapalıyken konum alınamazsa sebebi görünür', () async {
    final g = await gate(demo: false);
    expect((g as GateLocationError).message, 'Konum kapalı');
  });
}
