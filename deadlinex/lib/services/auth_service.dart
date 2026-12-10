import 'package:firebase_auth/firebase_auth.dart';

/// Pembungkus FirebaseAuth agar layar tidak memanggil Firebase langsung.
class AuthService {
  static FirebaseAuth get _auth => FirebaseAuth.instance;

  static Future<void> masuk(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  static Future<void> daftar(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  static Future<void> masukTamu() async {
    await _auth.signInAnonymously();
  }

  static Future<void> keluar() => _auth.signOut();

  static bool get isTamu => _auth.currentUser?.isAnonymous ?? false;

  /// Teks akun untuk menu: email, atau "Tamu".
  static String get labelAkun {
    final u = _auth.currentUser;
    if (u == null) return '';
    if (u.isAnonymous) return 'Tamu';
    return u.email ?? 'Pengguna';
  }
}
