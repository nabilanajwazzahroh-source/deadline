import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Mengubah error teknis menjadi pesan yang mudah dipahami pengguna.
String errorMessage(Object e) {
  // FirebaseAuthException turunan FirebaseException, jadi dicek lebih dulu.
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'user-disabled':
        return 'Akun ini dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'operation-not-allowed':
        return 'Metode login belum diaktifkan di Firebase Console.';
      default:
        return e.message ?? e.code;
    }
  }
  if (e is FirebaseException) {
    switch (e.code) {
      case 'permission-denied':
        return 'Akses ditolak. Periksa aturan keamanan Firestore.';
      case 'unavailable':
        return 'Tidak dapat terhubung ke server. Periksa koneksi internet.';
      default:
        return e.message ?? e.code;
    }
  }
  if (e is TimeoutException) return 'Koneksi lambat, mencoba lagi di latar.';
  return e.toString();
}
