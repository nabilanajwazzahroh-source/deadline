import 'date_helper.dart';

/// Validasi masukan pengguna pada formulir tugas.
class Validators {
  static String? title(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Nama tugas wajib diisi';
    if (s.length < 3) return 'Nama tugas minimal 3 karakter';
    if (s.length > 100) return 'Nama tugas maksimal 100 karakter';
    return null;
  }

  static String? course(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Mata kuliah wajib diisi';
    if (s.length < 2) return 'Mata kuliah minimal 2 karakter';
    if (s.length > 60) return 'Mata kuliah maksimal 60 karakter';
    return null;
  }

  static String? note(String? v) {
    if ((v ?? '').trim().length > 200) return 'Catatan maksimal 200 karakter';
    return null;
  }

  static String? email(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Email wajib diisi';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? password(String? v) {
    final s = v ?? '';
    if (s.isEmpty) return 'Kata sandi wajib diisi';
    if (s.length < 6) return 'Kata sandi minimal 6 karakter';
    return null;
  }

  /// [allowPast] = true saat mengedit tugas lama.
  static String? deadline(DateTime? d, {bool allowPast = false}) {
    if (d == null) return 'Tanggal deadline wajib dipilih';
    if (!allowPast && DateHelper.onlyDate(d).isBefore(DateHelper.today())) {
      return 'Deadline tidak boleh sebelum hari ini';
    }
    return null;
  }
}
