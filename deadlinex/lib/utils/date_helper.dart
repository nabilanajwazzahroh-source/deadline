const List<String> _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];
const List<String> _hari = [
  'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
];

class DateHelper {
  static DateTime today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  static DateTime onlyDate(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Contoh: "Jumat, 9 Oktober 2026"
  static String format(DateTime d) =>
      '${_hari[d.weekday - 1]}, ${d.day} ${_bulan[d.month - 1]} ${d.year}';

  /// Selisih hari dari hari ini (negatif = terlambat).
  static int daysLeft(DateTime deadline) =>
      onlyDate(deadline).difference(today()).inDays;

  static String relative(DateTime deadline) {
    final d = daysLeft(deadline);
    if (d < 0) return 'Terlambat ${-d} hari';
    if (d == 0) return 'Hari ini';
    if (d == 1) return 'Besok';
    return '$d hari lagi';
  }
}
