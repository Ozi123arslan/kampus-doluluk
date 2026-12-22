import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/occupancy.dart';
import '../models/venue.dart';
import '../services/opening_hours.dart';
import '../viewmodels/report_viewmodel.dart';
import '../viewmodels/venue_detail_viewmodel.dart';
import 'auth/sign_in_screen.dart';
import 'auth/verify_email_screen.dart';
import 'report_sheet.dart';
import 'widgets/info_banner.dart';
import 'widgets/occupancy_bar.dart';
import 'widgets/section_card.dart';

/// MEKAN DETAYI (View): fotoğraf, yüzde, bildirim dağılımı, "Buradayım, bildir".
class VenueDetailScreen extends ConsumerStatefulWidget {
  const VenueDetailScreen({super.key, required this.venueId});

  final String venueId;

  @override
  ConsumerState<VenueDetailScreen> createState() => _VenueDetailScreenState();
}

class _VenueDetailScreenState extends ConsumerState<VenueDetailScreen> {
  bool _justReported = false; // yeşil "Teşekkürler!" kutusu için

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(venueDetailProvider(widget.venueId));
    if (state == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildPhoto(state.venue),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _buildContent(state),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: _ReportButton(
                venueId: widget.venueId,
                onReport: () => _openReportSheet(state),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoto(Venue venue) {
    return SizedBox(
      height: 230,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            venue.photoAsset,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => const ColoredBox(color: AppColors.cardDark),
          ),
          const SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(padding: EdgeInsets.all(12), child: BackPill()),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildContent(VenueDetailState s) {
    final text = Theme.of(context).textTheme;
    final typeLabel = switch (s.venue.type) {
      VenueType.cafe => 'Kafe ☕',
      VenueType.dining => 'Yemekhane 🍽️',
      VenueType.gym => 'Spor salonu 🏋️',
    };

    return [
      if (s.isOffline)
        InfoBanner.offline(
          text: s.syncedAt == null
              ? 'Çevrimdışısın · Henüz kayıtlı bilgi yok'
              : 'Çevrimdışısın · Son güncelleme: ${timeAgo(s.syncedAt!, s.now)}',
        ),
      if (_justReported) InfoBanner.success(text: 'Teşekkürler! Bildirimin eklendi: ${s.title}'),
      Text(s.title, style: text.headlineMedium),
      const SizedBox(height: 4),
      Text(
        s.venue.hasOutdoor ? '$typeLabel · Açık alan var 🌴' : typeLabel,
        style: const TextStyle(fontSize: 14, color: AppColors.muted),
      ),
      const SizedBox(height: 16),
      _buildStatusCard(s),
      if (!s.isClosed) _buildCountsCard(s),
    ];
  }

  Widget _buildStatusCard(VenueDetailState s) {
    final status = s.status;
    const big = TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: AppColors.ink);
    const muted = TextStyle(fontSize: 14, color: AppColors.muted);

    if (s.isClosed) {
      return SectionCard(
        children: [
          const Text('Kapalı', style: big),
          const SizedBox(height: 6),
          Text(OpeningHours.nextOpening(s.venue.openingHours, s.now), style: muted),
          const SizedBox(height: 4),
          Text('Açılış saatleri: ${s.venue.openingHours.join(', ')}', style: muted),
        ],
      );
    }
    if (!status.hasData) {
      return SectionCard(
        children: [
          const Text('Veri yok', style: big),
          const SizedBox(height: 6),
          Text(
            'Son ${s.windowMin} dakikada bildirim yapılmadı. İlk bildiren sen ol.',
            style: muted,
          ),
        ],
      );
    }
    return SectionCard(
      children: [
        Text(status.level!.label, style: big),
        const SizedBox(height: 6),
        Text(
          '%${status.percent!.round()} dolu',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.muted),
        ),
        const SizedBox(height: 10),
        OccupancyBar(percent: status.percent!, level: status.level),
        const SizedBox(height: 12),
        const Text(
          'Anlık kullanıcı bildirimleri',
          style: TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        const SizedBox(height: 6),
        Text(
          '${status.lowConfidence ? 'Güven düşük 😕' : 'Güven normal'}'
          ' · son ${s.windowMin} dakikada ${status.reportCount} bildirim',
          style: muted,
        ),
      ],
    );
  }

  Widget _buildCountsCard(VenueDetailState s) {
    const colors = {
      OccupancyLevel.empty: AppColors.empty,
      OccupancyLevel.moderate: AppColors.moderate,
      OccupancyLevel.full: AppColors.full,
    };
    final last = s.status.lastReportAt;

    return SectionCard(
      children: [
        Text(
          'Son ${s.windowMin} dakika',
          style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.muted),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final level in OccupancyLevel.values)
              Padding(
                padding: const EdgeInsets.only(right: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.circle, size: 10, color: colors[level]),
                        const SizedBox(width: 6),
                        Text(
                          '${s.counts[level]}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    Text(level.label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          last == null ? 'Henüz bildirim yok' : 'Son bildirim ${timeAgo(last, s.now)}',
          style: const TextStyle(fontSize: 13, color: AppColors.muted),
        ),
      ],
    );
  }

  Future<void> _openReportSheet(VenueDetailState s) async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.background,
      builder: (_) => ReportSheet(venueId: widget.venueId, venueTitle: s.title),
    );
    if (sent == true && mounted) setState(() => _justReported = true);
  }
}

/// Alttaki buton. Hangi kurala takılındığını reportGateProvider söyler;
/// burada sadece her duruma uygun yazı ve davranış seçilir.
class _ReportButton extends ConsumerWidget {
  const _ReportButton({required this.venueId, required this.onReport});

  final String venueId;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gate = ref.watch(reportGateProvider(venueId));

    const report = 'Buradayım, bildir';
    final (String label, String hint, VoidCallback? onPressed) = switch (gate) {
      GateLoading() => (report, 'Yükleniyor…', null),
      GateOffline() => (report, 'Bildirim için internet gerekiyor', null),
      GateClosed() => (report, 'Mekan şu an kapalı', null),
      GateSignedOut() => (
        report,
        'Bildirim için okul e-postanla giriş yapman gerekiyor',
        () => _push(context, const SignInScreen()),
      ),
      GateUnverified() => (
        report,
        'Önce e-postanı doğrulaman gerekiyor',
        () => _push(context, const VerifyEmailScreen()),
      ),
      GateCooldown(:final remaining) => (
        'Tekrar bildirim: ${countdown(remaining)}',
        'Aynı mekana 15 dakikada bir bildirim yapabilirsin.',
        null,
      ),
      GateLocating() => (report, 'Konumun alınıyor…', null),
      GateLocationError(:final message) => (
        'Konumu tekrar dene',
        message,
        () => ref.invalidate(positionProvider),
      ),
      GateTooFar(:final distanceM, :final radiusM) => (
        report,
        'Mekana ${_distance(distanceM)} uzaktasın · '
            'bildirim için ${radiusM.round()} m içinde olmalısın',
        null,
      ),
      GateReady(:final distanceM) => (
        report,
        distanceM == null
            ? 'Demo modu açık · konum kontrol edilmiyor'
            : 'Mekana ${distanceM.round()} m uzaktasın · bildirim yapabilirsin',
        onReport,
      ),
    };
    final isWarning = gate is GateTooFar || gate is GateLocationError;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FilledButton(onPressed: onPressed, child: Text(label)),
        const SizedBox(height: 10),
        Text(
          hint,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: isWarning ? AppColors.warningInk : AppColors.muted),
        ),
      ],
    );
  }

  static String _distance(double m) =>
      m < 1000 ? '${m.round()} m' : '${(m / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';

  void _push(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
}
