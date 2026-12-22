import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../repositories/auth_repository.dart';
import 'providers.dart';

/// Giriş yapmış kullanıcı (yoksa null). Bütün ekranlar buradan öğrenir.
final currentUserProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).watchUser(),
);

/// Giriş/kayıt formunun durumu.
class AuthFormState {
  const AuthFormState({this.isBusy = false, this.error});
  final bool isBusy;
  final String? error;
}

/// GİRİŞ VIEWMODEL'İ: giriş, kayıt ve doğrulama işlemlerini yürütür.
/// Metotlar başarılıysa true döner; hata varsa mesaj `state.error`dadır.
class AuthViewModel extends Notifier<AuthFormState> {
  @override
  AuthFormState build() => const AuthFormState();

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<bool> signIn(String email, String password) =>
      _run(() => _repo.signIn(email: email.trim(), password: password));

  Future<bool> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) => _run(
    () => _repo.signUp(
      name: '${firstName.trim()} ${lastName.trim()}',
      email: email.trim(),
      password: password,
    ),
  );

  Future<bool> resendVerification() => _run(_repo.resendVerification);

  /// Butonla sorulursa henüz doğrulanmadığını da söyler.
  Future<bool> checkVerified() async {
    var verified = false;
    final ok = await _run(() async => verified = await _repo.refreshVerification());
    if (ok && !verified) {
      state = const AuthFormState(
        error: 'Henüz doğrulanmamış görünüyor. E-postadaki bağlantıya tıkladın mı?',
      );
    }
    return verified;
  }

  /// Ekran açıkken arka planda sessizce sorar; hata göstermez.
  Future<bool> checkVerifiedSilently() async {
    try {
      return await _repo.refreshVerification();
    } catch (_) {
      return false;
    }
  }

  Future<void> signOut() => _repo.signOut();

  void clearError() {
    if (state.error != null) state = const AuthFormState();
  }

  Future<bool> _run(Future<Object?> Function() action) async {
    state = const AuthFormState(isBusy: true);
    try {
      await action();
      state = const AuthFormState();
      return true;
    } on AuthException catch (e) {
      state = AuthFormState(error: e.message);
      return false;
    } catch (_) {
      state = const AuthFormState(error: 'Beklenmeyen bir sorun oluştu. Tekrar dene.');
      return false;
    }
  }
}

final authViewModelProvider = NotifierProvider<AuthViewModel, AuthFormState>(AuthViewModel.new);
