import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Aplikasi')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(Icons.event_note,
              size: 72, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text('DeadlineX',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          const Text(
            'Pengingat Tugas dan Deadline Perkuliahan\nVersi 1.2.0 (Cloud Firestore)',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          const Text(
            'Aplikasi membantu mahasiswa mencatat tugas, memantau deadline, '
                'dan menandai status penyelesaian. Data disimpan di cloud '
                'menggunakan Firebase Cloud Firestore dengan login anonim, '
                'sehingga tersinkron secara real time.\n\n'
                'Catatan: versi MVP ini belum menyediakan notifikasi otomatis '
                'saat deadline tiba.',
          ),
          const SizedBox(height: 20),
          const Text('Pengembang:\n'
              '• Nabila Najwazzahroh (240605110050)\n'
              '• Jihan Nabila Falahi (240605110202)\n'
              'Kelas E – Teknik Informatika, UIN Maulana Malik Ibrahim Malang'),
        ],
      ),
    );
  }
}
