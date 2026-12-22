import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../widgets/section_card.dart';

/// Giriş ve kayıt ekranlarının ortak iskeleti: geri düğmesi, başlık,
/// form alanları, altta ana buton ve diğer ekrana geçiş bağlantısı.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.fields,
    required this.error,
    required this.buttonLabel,
    required this.isBusy,
    required this.onSubmit,
    required this.switchQuestion,
    required this.switchLabel,
    required this.onSwitch,
  });

  final String title;
  final String subtitle;
  final List<Widget> fields;
  final String? error;
  final String buttonLabel;
  final bool isBusy;
  final VoidCallback? onSubmit; // null: form eksik ya da hatalı
  final String switchQuestion;
  final String switchLabel;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Align(alignment: Alignment.centerLeft, child: BackPill()),
            const SizedBox(height: 24),
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(subtitle, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
            const SizedBox(height: 24),
            ...fields,
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(error!, style: const TextStyle(color: AppColors.danger)),
              ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: isBusy ? null : onSubmit,
              child: Text(isBusy ? 'Bekle…' : buttonLabel),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(switchQuestion, style: const TextStyle(color: AppColors.muted)),
                TextButton(onPressed: isBusy ? null : onSwitch, child: Text(switchLabel)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Üstünde etiketi, altında yardım/hata yazısı olan metin kutusu.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.helper,
    this.error,
    this.isPassword = false,
    this.isEmail = false,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final String? helper;
  final String? error;
  final bool isPassword;
  final bool isEmail;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            onChanged: (_) => onChanged(),
            obscureText: isPassword,
            autocorrect: !isPassword && !isEmail,
            enableSuggestions: !isPassword && !isEmail,
            keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.text,
            textCapitalization: isPassword || isEmail
                ? TextCapitalization.none
                : TextCapitalization.words,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              helperText: helper,
              helperMaxLines: 2,
              errorText: error,
              errorMaxLines: 3,
              enabledBorder: border(AppColors.line),
              focusedBorder: border(AppColors.accent),
              errorBorder: border(AppColors.danger),
              focusedErrorBorder: border(AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}
