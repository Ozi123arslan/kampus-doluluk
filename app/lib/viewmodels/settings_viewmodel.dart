import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config.dart';
import 'auth_viewmodel.dart';
import 'providers.dart';

/// Demo modu ayarını sadece doğrulanmış ekip hesapları görür.
final isTeamMemberProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider).value;
  return user != null && user.isVerified && AppConfig.teamEmails.contains(user.email.toLowerCase());
});

/// AYARLAR VIEWMODEL'İ: demo modu açık mı? Telefonda (Hive) saklanır.
class SettingsViewModel extends Notifier<bool> {
  @override
  bool build() => ref.watch(isTeamMemberProvider) && ref.watch(localCacheProvider).readDemoMode();

  Future<void> setDemoMode(bool value) async {
    state = value;
    await ref.read(localCacheProvider).saveDemoMode(value);
  }

  /// Koddaki mekan listesini (koordinatlar) Firestore'a yazar.
  Future<bool> uploadVenues() async {
    try {
      await ref.read(venueRepositoryProvider).uploadSeedVenues();
      return true;
    } catch (_) {
      return false;
    }
  }
}

final demoModeProvider = NotifierProvider<SettingsViewModel, bool>(SettingsViewModel.new);
