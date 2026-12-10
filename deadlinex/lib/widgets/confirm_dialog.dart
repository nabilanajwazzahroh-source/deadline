import 'package:flutter/material.dart';

Future<bool> confirmDelete(BuildContext context, String taskTitle) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hapus tugas?'),
      content: Text('Tugas "$taskTitle" akan dihapus dari daftar.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  return result ?? false;
}

Future<bool> confirmKeluar(BuildContext context, {required bool tamu}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Keluar?'),
      content: Text(tamu
          ? 'Anda masuk sebagai tamu. Jika keluar, tugas tamu ini tidak '
          'bisa dibuka lagi.'
          : 'Anda akan keluar dari akun ini.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Keluar'),
        ),
      ],
    ),
  );
  return result ?? false;
}
