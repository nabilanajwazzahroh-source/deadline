import 'package:flutter/material.dart';

/// Ringkasan jumlah tugas: total, belum selesai, selesai.
class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.total,
    required this.pending,
    required this.done,
    this.overdue = 0,
  });

  final int total;
  final int pending;
  final int done;
  final int overdue;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      color: cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            _item(context, 'Total', total, Icons.list_alt),
            _item(context, 'Belum', pending, Icons.pending_actions),
            _item(context, 'Selesai', done, Icons.check_circle_outline),
            _item(context, 'Terlambat', overdue, Icons.warning_amber_rounded),
          ],
        ),
      ),
    );
  }

  Widget _item(BuildContext context, String label, int value, IconData icon) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: cs.onPrimaryContainer),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: cs.onPrimaryContainer,
            ),
          ),
          Text(label, style: TextStyle(color: cs.onPrimaryContainer)),
        ],
      ),
    );
  }
}
