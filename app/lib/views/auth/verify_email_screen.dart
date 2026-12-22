import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../widgets/section_card.dart';

/// E-POSTA DOĞRULAMA (View). Ekran açıkken 5 saniyede bir doğrulandı mı diye
/// kendisi de sorar; bağlantıya tıklayan kullanıcı dönünce ekran kapanır.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  Timer? _timer;
  bool _resent = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final verified = await ref.read(authViewModelProvider.notifier).checkVerifiedSilently();
      if (verified) _close();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _close() {
    if (!mounted || _closing) return;
    _closing = true;
    _timer?.cancel();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('E-postan doğrulandı 🎉')));
    Navigator.pop(context);
  }

  Future<void> _check() async {
    final verified = await ref.read(authViewModelProvider.notifier).checkVerified();
    if (verified) _close();
  }

  Future<void> _resend() async {
    final ok = await ref.read(authViewModelProvider.notifier).resendVerification();
    if (mounted && ok) setState(() => _resent = true);
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(authViewModelProvider);
    final email = ref.watch(currentUserProvider).value?.email ?? '';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Align(alignment: Alignment.centerLeft, child: BackPill()),
            const SizedBox(height: 48),
            Center(
              child: Container(
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.mail_outline, size: 40, color: AppColors.accent),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'E-postanı doğrula',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: email,
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
                  ),
                  const TextSpan(
                    text:
                        ' adresine bir doğrulama bağlantısı gönderdik. '
                        'Bağlantıya tıkladıktan sonra buraya dön.',
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: AppColors.muted),
            ),
            const SizedBox(height: 48),
            if (form.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  form.error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.danger),
                ),
              ),
            FilledButton(
              onPressed: form.isBusy ? null : _check,
              child: Text(form.isBusy ? 'Bekle…' : 'Doğruladım, devam et'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: form.isBusy || _resent ? null : _resend,
              child: Text(_resent ? 'E-posta tekrar gönderildi' : 'E-postayı tekrar gönder'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Gelmediyse spam klasörünü kontrol et.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
