/// Uygulamanın sabit ayarları tek yerde.
class AppConfig {
  /// Sadece bu uzantıyla biten adresler kayıt olabilir ve bildirim yapabilir.
  static const schoolDomain = '@std.yildiz.edu.tr';

  /// Bir kişi aynı mekana en fazla bu sıklıkla bildirim yapabilir.
  /// (firestore.rules içindeki 900000 ms ile aynı olmalı.)
  static const reportCooldown = Duration(minutes: 15);

  /// Demo modunu görebilen ekip hesapları (hepsi küçük harf).
  /// TODO(ekip): kendi okul adreslerinizi yazın; aynı liste firestore.rules'ta da var.
  static const teamEmails = <String>{
    'oguzhan.arslan1@std.yildiz.edu.tr',
    'sila.bayir@std.yildiz.edu.tr',
    'rabia.sahin1@std.yildiz.edu.tr',
  };

  /// Hava durumu için kampüsün konumu.
  static const campusLat = 41.0258;
  static const campusLng = 28.8890;

  static bool isSchoolEmail(String email) {
    final e = email.trim().toLowerCase();
    return e.endsWith(schoolDomain) && e.length > schoolDomain.length;
  }

  /// Yazılan adres okul e-postası olamayacaksa hata metni döndürür.
  /// "ayse@std.yil" gibi henüz bitmemiş adreslerde kullanıcıyı uyarmaz.
  static String? schoolEmailError(String input) {
    final email = input.trim().toLowerCase();
    final at = email.indexOf('@');
    if (at == -1 || schoolDomain.startsWith(email.substring(at))) return null;
    return 'Bu adres okul e-postası değil. '
        'Sadece $schoolDomain ile biten adresler kabul edilir.';
  }
}
