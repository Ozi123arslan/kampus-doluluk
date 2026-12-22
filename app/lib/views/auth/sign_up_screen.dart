import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'auth_widgets.dart';
import 'sign_in_screen.dart';
import 'verify_email_screen.dart';

/// KAYIT (View)
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    for (final c in [_firstName, _lastName, _email, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  void _changed() {
    ref.read(authViewModelProvider.notifier).clearError();
    setState(() {});
  }

  Future<void> _submit() async {
    final ok = await ref
        .read(authViewModelProvider.notifier)
        .signUp(
          firstName: _firstName.text,
          lastName: _lastName.text,
          email: _email.text,
          password: _password.text,
        );
    if (!ok || !mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const VerifyEmailScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(authViewModelProvider);
    final isValid =
        _firstName.text.trim().isNotEmpty &&
        _lastName.text.trim().isNotEmpty &&
        AppConfig.isSchoolEmail(_email.text) &&
        _password.text.length >= 8;

    return AuthScaffold(
      title: 'Okul mailinle kayıt ol',
      subtitle: 'Kayıttan sonra e-postana bir doğrulama bağlantısı göndereceğiz.',
      fields: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: LabeledField(label: 'Ad', controller: _firstName, onChanged: _changed),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: LabeledField(label: 'Soyad', controller: _lastName, onChanged: _changed),
            ),
          ],
        ),
        LabeledField(
          label: 'Okul e-postası',
          controller: _email,
          onChanged: _changed,
          isEmail: true,
          helper: 'Sadece ${AppConfig.schoolDomain} adresleri kabul edilir.',
          error: AppConfig.schoolEmailError(_email.text),
        ),
        LabeledField(
          label: 'Şifre',
          controller: _password,
          onChanged: _changed,
          isPassword: true,
          helper: 'En az 8 karakter.',
        ),
      ],
      error: form.error,
      buttonLabel: 'Kayıt ol',
      isBusy: form.isBusy,
      onSubmit: isValid ? _submit : null,
      switchQuestion: 'Zaten hesabın var mı?',
      switchLabel: 'Giriş yap',
      onSwitch: () {
        ref.read(authViewModelProvider.notifier).clearError();
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SignInScreen()));
      },
    );
  }
}
