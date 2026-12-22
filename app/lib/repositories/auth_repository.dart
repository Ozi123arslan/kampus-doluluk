import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

/// Kullanıcıya gösterilecek Türkçe hata.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
}

/// Firebase Auth ile konuşan TEK yer.
class AuthRepository {
  AuthRepository(this._auth);
  final FirebaseAuth _auth;

  /// Giriş/çıkış, ad değişikliği ve e-posta doğrulaması olunca yeni değer verir.
  Stream<AppUser?> watchUser() => _auth.userChanges().map(_toAppUser);

  AppUser? _toAppUser(User? u) => u == null
      ? null
      : AppUser(
          id: u.uid,
          name: u.displayName ?? '',
          email: u.email ?? '',
          isVerified: u.emailVerified,
        );

  Future<AppUser> signIn({required String email, required String password}) => _guard(() async {
    final result = await _auth.signInWithEmailAndPassword(email: email, password: password);
    return _toAppUser(result.user)!;
  });

  /// Hesabı açar, adı kaydeder, doğrulama e-postasını gönderir.
  Future<void> signUp({required String name, required String email, required String password}) =>
      _guard(() async {
        final result = await _auth.createUserWithEmailAndPassword(email: email, password: password);
        await result.user!.updateDisplayName(name);
        await _sendVerification(result.user!);
        await result.user!.reload(); // ad ekrana da yansısın
      });

  Future<void> resendVerification() => _guard(() => _sendVerification(_auth.currentUser!));

  Future<void> _sendVerification(User user) async {
    await _auth.setLanguageCode('tr'); // e-posta Türkçe gelsin
    await user.sendEmailVerification();
  }

  /// Bağlantıya tıklandı mı diye sunucuya sorar.
  Future<bool> refreshVerification() => _guard(() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    final verified = _auth.currentUser?.emailVerified ?? false;
    // Kimlik kartını (token) yenile: Firestore kuralları doğrulamayı oradan okur.
    if (verified) await _auth.currentUser!.getIdToken(true);
    return verified;
  });

  Future<void> signOut() => _auth.signOut();

  /// Firebase'in İngilizce hata kodlarını anlaşılır Türkçe mesaja çevirir.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw AuthException(switch (e.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'E-posta ya da şifre hatalı.',
        'email-already-in-use' => 'Bu e-postayla zaten bir hesap var. Giriş yapmayı dene.',
        'weak-password' => 'Şifre çok zayıf. En az 8 karakter kullan.',
        'invalid-email' => 'E-posta adresi geçersiz.',
        'network-request-failed' => 'İnternet bağlantısı yok.',
        'too-many-requests' => 'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.',
        _ => 'Bir sorun oluştu (${e.code}).',
      });
    }
  }
}
