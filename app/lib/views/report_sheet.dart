import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../models/occupancy.dart';
import '../viewmodels/report_viewmodel.dart';

/// BİLDİRİM PANELİ (View): alttan açılır, tek dokunuşla bildirim gönderir.
/// Gönderim başarılıysa `true` ile kapanır.
class ReportSheet extends ConsumerStatefulWidget {
  const ReportSheet({super.key, required this.venueId, required this.venueTitle});

  final String venueId;
  final String venueTitle;

  @override
  ConsumerState<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<ReportSheet> {
  String? _error;

  Future<void> _send(OccupancyLevel level) async {
    setState(() => _error = null);
    final error = await ref
        .read(reportViewModelProvider.notifier)
        .send(venueId: widget.venueId, level: level);
    if (!mounted) return; // panel bu arada kapatıldıysa
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSending = ref.watch(reportViewModelProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.venueTitle} şu an nasıl?',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Mekanın anlık durumunu seç, tek dokunuş yeter.',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _LevelButton(
                  level: OccupancyLevel.empty,
                  hint: 'Yer var',
                  color: AppColors.empty,
                  foreground: AppColors.ink,
                  onTap: isSending ? null : _send,
                ),
                const SizedBox(width: 10),
                _LevelButton(
                  level: OccupancyLevel.moderate,
                  hint: 'Yer bulunur',
                  color: AppColors.moderate,
                  foreground: AppColors.ink,
                  onTap: isSending ? null : _send,
                ),
                const SizedBox(width: 10),
                _LevelButton(
                  level: OccupancyLevel.full,
                  hint: 'Yer yok',
                  color: AppColors.full,
                  foreground: Colors.white,
                  onTap: isSending ? null : _send,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                isSending
                    ? 'Gönderiliyor…'
                    : _error ?? 'Aynı mekana 15 dakikada bir bildirim yapabilirsin.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: !isSending && _error != null ? AppColors.danger : AppColors.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelButton extends StatelessWidget {
  const _LevelButton({
    required this.level,
    required this.hint,
    required this.color,
    required this.foreground,
    required this.onTap,
  });

  final OccupancyLevel level;
  final String hint;
  final Color color;
  final Color foreground;
  final void Function(OccupancyLevel)? onTap; // null: gönderim sürüyor

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Opacity(
        opacity: onTap == null ? 0.5 : 1,
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap == null ? null : () => onTap!(level),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Column(
                children: [
                  Text(
                    level.label,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: foreground),
                  ),
                  const SizedBox(height: 2),
                  Text(hint, style: TextStyle(fontSize: 12, color: foreground)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
