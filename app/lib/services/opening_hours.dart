/// "11:30-14:30" biçimindeki saat aralıklarıyla ilgili hesaplar.
/// Saf fonksiyonlar: test edilebilir.
class OpeningHours {
  static int _minutes(String hhmm) {
    final parts = hhmm.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  /// Liste boşsa mekanın saati bilinmiyor demektir, açık kabul edilir.
  static bool isOpen(List<String> ranges, DateTime now) {
    if (ranges.isEmpty) return true;
    final t = now.hour * 60 + now.minute;
    return ranges.any((r) {
      final parts = r.split('-');
      return t >= _minutes(parts[0]) && t < _minutes(parts[1]);
    });
  }

  /// "Açılış: bugün 17:00" ya da "Açılış: yarın 11:30".
  static String nextOpening(List<String> ranges, DateTime now) {
    final t = now.hour * 60 + now.minute;
    final starts = ranges.map((r) => r.split('-').first).toList()
      ..sort((a, b) => _minutes(a).compareTo(_minutes(b)));
    for (final s in starts) {
      if (_minutes(s) > t) return 'Açılış: bugün $s';
    }
    return 'Açılış: yarın ${starts.first}';
  }
}
