import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../models/app_user.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/settings_viewmodel.dart';
import 'auth/sign_in_screen.dart';
import 'auth/verify_email_screen.dart';
import 'widgets/section_card.dart';

/// PROFİL (View)
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final isTeam = ref.watch(isTeamMemberProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Text('Profil', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          if (user == null)
            const _SignedOutCard()
          else ...[
            _HeaderCard(user: user),
            _AccountCard(user: user),
            if (isTeam) const _TeamSettingsCard(),
            const SizedBox(height: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: Color(0xFFE9B4B4)),
              ),
              onPressed: () => ref.read(authViewModelProvider.notifier).signOut(),
              child: const Text('Çıkış yap'),
            ),
          ],
        ],
      ),
    );
  }
}

class _SignedOutCard extends StatelessWidget {
  const _SignedOutCard();

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      children: [
        Text('Giriş yapmadın', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        const Text(
          'Mekanların durumunu görmek için girişe gerek yok. '
          'Bildirim yapmak için okul e-postanla giriş yap.',
          style: TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () =>
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SignInScreen())),
          child: const Text('Giriş yap'),
        ),
      ],
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.accentSoft,
              child: Text(
                user.initials,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accent,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _VerifiedBadge(isVerified: user.isVerified),
                ],
              ),
            ),
          ],
        ),
        if (!user.isVerified) ...[
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const VerifyEmailScreen()),
            ),
            child: const Text('E-postanı doğrula'),
          ),
        ],
      ],
    );
  }
}

class _VerifiedBadge extends StatelessWidget {
  const _VerifiedBadge({required this.isVerified});
  final bool isVerified;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isVerified ? AppColors.successSoft : AppColors.warningSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        isVerified ? 'Doğrulandı ✓' : 'Doğrulanmadı',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isVerified ? AppColors.successInk : AppColors.warningInk,
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 15, color: AppColors.ink)),
        ],
      ),
    );

    return SectionCard(
      children: [
        const Text(
          'Hesap bilgileri',
          style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.muted),
        ),
        row('Ad', user.firstName),
        row('Soyad', user.lastName),
        row('E-posta', user.email),
      ],
    );
  }
}

/// Sadece ekip hesaplarında görünür.
class _TeamSettingsCard extends ConsumerWidget {
  const _TeamSettingsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.read(demoModeProvider.notifier);

    return SectionCard(
      children: [
        const Text(
          'Ayarlar',
          style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.muted),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Demo modu',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    'Konum kontrolünü kapatır · sadece ekip hesaplarında görünür',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            Switch(value: ref.watch(demoModeProvider), onChanged: settings.setDemoMode),
          ],
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            final ok = await settings.uploadVenues();
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  ok ? 'Mekan verileri yüklendi' : 'Yüklenemedi. Kuralları kontrol et.',
                ),
              ),
            );
          },
          child: const Text('Mekan verilerini yükle'),
        ),
      ],
    );
  }
}
