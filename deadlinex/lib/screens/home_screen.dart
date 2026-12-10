import 'package:flutter/material.dart';

import '../controllers/task_controller.dart';
import '../models/task.dart';
import '../services/auth_service.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/guarded.dart';
import '../widgets/summary_card.dart';
import '../widgets/task_card.dart';
import 'about_screen.dart';
import 'task_detail_screen.dart';
import 'task_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final TaskController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TaskController get controller => widget.controller;
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static const _tabs = [
    (TaskFilter.all, 'Semua', 'Belum ada tugas.\nKetuk tombol + untuk menambah.'),
    (TaskFilter.pending, 'Belum', 'Tidak ada tugas yang belum selesai.'),
    (TaskFilter.done, 'Selesai', 'Belum ada tugas yang selesai.'),
  ];

  Future<void> _keluar(BuildContext context) async {
    if (await confirmKeluar(context, tamu: AuthService.isTamu)) {
      await AuthService.keluar();
    }
  }

  Future<void> _delete(BuildContext context, Task task) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await confirmDelete(context, task.title)) return;
    final ok = await runGuarded(messenger, () => controller.delete(task.id));
    if (!ok) return;
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: const Text('Tugas dihapus'),
        action: SnackBarAction(
          label: 'URUNGKAN',
          onPressed: () => runGuarded(messenger, () => controller.restore(task)),
        ),
      ));
  }

  void _openForm(BuildContext context, {Task? task}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(controller: controller, task: task),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('DeadlineX'),
          actions: [
            PopupMenuButton<String>(
              tooltip: 'Akun',
              icon: const Icon(Icons.account_circle_outlined),
              onSelected: (_) => _keluar(context),
              itemBuilder: (_) => [
                PopupMenuItem<String>(
                  enabled: false,
                  child: Text(AuthService.labelAkun),
                ),
                const PopupMenuItem<String>(
                  value: 'keluar',
                  child: Text('Keluar'),
                ),
              ],
            ),
            IconButton(
              tooltip: 'Tentang aplikasi',
              icon: const Icon(Icons.info_outline),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              ),
            ),
          ],
          bottom: TabBar(tabs: [for (final t in _tabs) Tab(text: t.$2)]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(context),
          icon: const Icon(Icons.add),
          label: const Text('Tambah Tugas'),
        ),
        body: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            if (controller.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (controller.error != null && controller.total == 0) {
              return EmptyState(
                  message: 'Gagal memuat data.\n${controller.error}');
            }
            return Column(
              children: [
                SummaryCard(
                  total: controller.total,
                  pending: controller.pendingCount,
                  done: controller.doneCount,
                  overdue: controller.overdueCount,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: TextField(
                    controller: _search,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Cari tugas atau mata kuliah',
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      for (final t in _tabs)
                        _buildList(context, t.$1, t.$3),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, TaskFilter filter, String empty) {
    final tasks = controller.tasksFor(filter, query: _query);
    if (tasks.isEmpty) {
      return EmptyState(
        message: _query.isEmpty
            ? empty
            : 'Tidak ada tugas yang cocok dengan "$_query".',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 6, bottom: 96),
      itemCount: tasks.length,
      itemBuilder: (context, i) {
        final task = tasks[i];
        return TaskCard(
          key: ValueKey(task.id),
          task: task,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  TaskDetailScreen(controller: controller, taskId: task.id),
            ),
          ),
          onToggle: () => runGuarded(
            ScaffoldMessenger.of(context),
                () => controller.toggleDone(task.id),
          ),
          onMenu: (m) => m == TaskMenu.edit
              ? _openForm(context, task: task)
              : _delete(context, task),
        );
      },
    );
  }
}
