/// Giriş yapmış kullanıcı. Firebase'in User sınıfını ekranlara taşımıyoruz;
/// ekranların ihtiyacı olan dört bilgi yeterli.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.isVerified,
  });

  final String id;
  final String name; // "Ayşe Yılmaz"
  final String email;
  final bool isVerified;

  /// Son kelime soyad, öncesi ad.
  String get lastName => name.contains(' ') ? name.substring(name.lastIndexOf(' ') + 1) : '';
  String get firstName => name.contains(' ') ? name.substring(0, name.lastIndexOf(' ')) : name;

  /// Profil dairesindeki baş harfler: "AY".
  String get initials => name.split(' ').where((p) => p.isNotEmpty).map((p) => p[0]).take(2).join();
}
