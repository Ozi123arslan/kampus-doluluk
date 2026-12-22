import '../models/occupancy.dart';

/// "az önce", "12 dk önce", "3 sa önce", "2 gün önce"
String timeAgo(DateTime time, DateTime now) {
  final d = now.difference(time);
  if (d.inMinutes < 1) return 'az önce';
  if (d.inMinutes < 60) return '${d.inMinutes} dk önce';
  if (d.inHours < 24) return '${d.inHours} sa önce';
  return '${d.inDays} gün önce';
}

/// Karttaki açıklama: "4 bildirim · 2 dk önce · güven düşük".
String statusMeta(OccupancyStatus s, DateTime now, {required bool isOffline}) {
  if (!s.hasData) return 'Son bildirim yok';
  final ago = timeAgo(s.lastReportAt!, now);
  if (isOffline) return 'Son bilinen durum · $ago';
  return '${s.reportCount} bildirim · $ago${s.lowConfidence ? ' · güven düşük' : ''}';
}

/// "14:59"
String countdown(Duration d) {
  final m = d.inMinutes.toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}
