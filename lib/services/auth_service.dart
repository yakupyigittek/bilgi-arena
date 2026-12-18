import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  static const _googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId: _googleServerClientId.isEmpty
        ? null
        : _googleServerClientId,
  );

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ─── Email / Şifre ──────────────────────────────────────────────────────────

  Future<UserCredential?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Bir hata oluştu. Lütfen tekrar deneyin.';
    }
  }

  Future<UserCredential?> signUpWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleSignUpException(e);
    } catch (e) {
      throw 'Bir hata oluştu. Lütfen tekrar deneyin.';
    }
  }

  // ─── Google Sign-In ─────────────────────────────────────────────────────────

  /// Google hesabıyla giriş yapar veya hesap yoksa oluşturur.
  /// Dönen [UserCredential] üzerinden [user.displayName] ve [user.email]
  /// kullanılabilir; Firestore kaydı [UserDataSetupWrapper] tarafından yapılır.
  Future<UserCredential?> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        // Web platformunda redirect akışı, özellikle mobil Safari/PWA ortamlarında popup'a göre daha güvenilir.
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();

        // Kullanıcı giriş yapmak istediğinde hesabı seçtirtmek için ek parametre:
        googleProvider.setCustomParameters({'prompt': 'select_account'});

        await _auth.signInWithRedirect(googleProvider);
        return null;
      } else {
        if (_googleServerClientId.isEmpty ||
            _googleServerClientId.startsWith('YOUR_')) {
          throw 'Google Sign-In ayarı eksik. '
              'GOOGLE_SERVER_CLIENT_ID değerini .firebase-config.json içine ekleyin.';
        }

        // Mobil (Android/iOS) platformu için
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          // Kullanıcı pencereyi kapattı
          return null;
        }

        // Google token'larını al
        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;

        // Firebase credential oluştur
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        // Firebase'e giriş yap
        return await _auth.signInWithCredential(credential);
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Google ile giriş yapılırken bir hata oluştu: $e';
    }
  }

  // ─── Çıkış / Silme ──────────────────────────────────────────────────────────

  Future<void> signOut() async {
    try {
      await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
    } catch (e) {
      throw 'Çıkış yapılırken bir hata oluştu.';
    }
  }

  Future<void> deleteUser() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.delete();
      }
    } catch (e) {
      throw 'Kullanıcı silinirken bir hata oluştu: $e';
    }
  }

  // ─── Hata Yönetimi ──────────────────────────────────────────────────────────

  String _handleSignUpException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Şifre çok zayıf. Lütfen daha güçlü bir şifre seçin.';
      case 'email-already-in-use':
        return 'Bu email adresi zaten kullanılıyor.';
      case 'invalid-email':
        return 'Geçersiz email adresi.';
      case 'operation-not-allowed':
        return 'Email/Password kaydı şu anda aktif değil. Lütfen Firebase Console\'dan aktif edin.';
      default:
        return 'Kayıt olurken bir hata oluştu: ${e.message ?? e.code}';
    }
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Bu email adresine kayıtlı kullanıcı bulunamadı.';
      case 'wrong-password':
        return 'Yanlış şifre girdiniz.';
      case 'invalid-email':
        return 'Geçersiz email adresi.';
      case 'invalid-credential':
        return 'Email veya şifre hatalı. Lütfen bilgilerinizi kontrol edin.';
      case 'user-disabled':
        return 'Bu kullanıcı hesabı devre dışı bırakılmış.';
      case 'too-many-requests':
        return 'Çok fazla deneme yapıldı. Lütfen daha sonra tekrar deneyin.';
      case 'operation-not-allowed':
        return 'Email/Password girişi şu anda aktif değil. Lütfen Firebase Console\'dan aktif edin.';
      case 'account-exists-with-different-credential':
        return 'Bu email farklı bir giriş yöntemiyle kayıtlı.';
      default:
        return 'Giriş yapılırken bir hata oluştu: ${e.message ?? e.code}';
    }
  }
}
