import 'dart:async';

import 'package:flutter/material.dart';

import '../utils/error_message.dart';

/// Menjalankan operasi Firestore; bila gagal, tampilkan SnackBar.
/// Mengembalikan true jika berhasil.
///
/// [TimeoutException] dianggap berhasil: data sudah masuk antrean lokal
/// Firestore dan akan disinkronkan saat koneksi kembali.
Future<bool> runGuarded(
    ScaffoldMessengerState messenger,
    Future<void> Function() action,
    ) async {
  try {
    await action();
    return true;
  } on TimeoutException {
    return true;
  } catch (e) {
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text('Gagal: ${errorMessage(e)}')));
    return false;
  }
}
