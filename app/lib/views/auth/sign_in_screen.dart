import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'auth_widgets.dart';
import 'sign_up_screen.dart';
import 'verify_email_screen.dart';

/// GİRİŞ (View)
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _changed() {
    ref.read(authViewModelProvider.notifier).clearError();
    setState(() {}); // butonun açık/kapalı hali yeniden hesaplansın
  }

  Future<void> _submit() async {
    final ok = await ref.read(authViewModelProvider.notifier).signIn(_email.text, _password.text);
    if (!ok || !mounted) return;
    // Doğrulanmamış hesap doğrulama ekranına, diğeri geldiği yere döner.
    final verified = await ref.read(authViewModelProvider.notifier).checkVerifiedSilently();
    if (!mounted) return;
    if (verified) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const VerifyEmailScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(authViewModelProvider);
    final isValid = AppConfig.isSchoolEmail(_email.text) && _password.text.isNotEmpty;

    return AuthScaffold(
      title: 'Okul mailinle giriş yap',
      subtitle: 'Bildirim yapabilmek için YTÜ öğrenci e-postanı kullan.',
      fields: [
        LabeledField(
          label: 'Okul e-postası',
          controller: _email,
          onChanged: _changed,
          isEmail: true,
          helper: 'Sadece ${AppConfig.schoolDomain} adresleri kabul edilir.',
          error: AppConfig.schoolEmailError(_email.text),
        ),
        LabeledField(label: 'Şifre', controller: _password, onChanged: _changed, isPassword: true),
      ],
      error: form.error,
      buttonLabel: 'Giriş yap',
      isBusy: form.isBusy,
      onSubmit: isValid ? _submit : null,
      switchQuestion: 'Hesabın yok mu?',
      switchLabel: 'Kayıt ol',
      onSwitch: () {
        ref.read(authViewModelProvider.notifier).clearError();
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SignUpScreen()));
      },
    );
  }
}
