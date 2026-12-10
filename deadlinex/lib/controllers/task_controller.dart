import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../repositories/task_repository.dart';
import '../utils/date_helper.dart';
import '../utils/error_message.dart';

enum TaskFilter { all, pending, done }

/// Logika aplikasi: mendengarkan daftar tugas dari repositori (real time)
/// dan meneruskan perubahan (tambah/ubah/hapus) ke repositori.
class TaskController extends ChangeNotifier {
  TaskController(this._repo) {
    _sub = _repo.watch().listen(_onData, onError: _onError);
  }

  final TaskRepository _repo;
  late final StreamSubscription<List<Task>> _sub;
  List<Task> _tasks = const [];
  bool _loading = true;
  String? _error;

  bool get isLoading => _loading;

  /// Pesan error pembacaan data (null jika normal).
  String? get error => _error;
  int get total => _tasks.length;
  int get doneCount => _tasks.where((t) => t.isDone).length;
  int get pendingCount => total - doneCount;

  /// Jumlah tugas belum selesai yang deadline-nya sudah lewat.
  int get overdueCount => _tasks
      .where((t) => !t.isDone && DateHelper.daysLeft(t.deadline) < 0)
      .length;

  void _onData(List<Task> data) {
    _tasks = data;
    _loading = false;
    _error = null;
    notifyListeners();
  }

  void _onError(Object e) {
    _loading = false;
    _error = errorMessage(e);
    notifyListeners();
  }

  /// Daftar terurut: belum selesai (deadline terdekat) lalu yang selesai.
  List<Task> tasksFor(TaskFilter filter, {String query = ''}) {
    final q = query.trim().toLowerCase();
    final list = _tasks.where((t) {
      if (q.isNotEmpty &&
          !t.title.toLowerCase().contains(q) &&
          !t.course.toLowerCase().contains(q)) {
        return false;
      }
      switch (filter) {
        case TaskFilter.all:
          return true;
        case TaskFilter.pending:
          return !t.isDone;
        case TaskFilter.done:
          return t.isDone;
      }
    }).toList();
    list.sort((a, b) {
      if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
      final c = a.deadline.compareTo(b.deadline);
      return c != 0 ? c : a.createdAt.compareTo(b.createdAt);
    });
    return list;
  }

  Task? findById(String id) {
    for (final t in _tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<void> add({
    required String title,
    required String course,
    required DateTime deadline,
    String note = '',
  }) =>
      _repo.add(
        title: title.trim(),
        course: course.trim(),
        deadline: DateHelper.onlyDate(deadline),
        note: note.trim(),
      );

  Future<void> update(
      String id, {
        required String title,
        required String course,
        required DateTime deadline,
        String note = '',
      }) =>
      _repo.update(
        id,
        title: title.trim(),
        course: course.trim(),
        deadline: DateHelper.onlyDate(deadline),
        note: note.trim(),
      );

  Future<void> toggleDone(String id) async {
    final t = findById(id);
    if (t == null) return;
    await _repo.setDone(id, !t.isDone);
  }

  Future<void> delete(String id) => _repo.delete(id);

  /// Dipakai untuk membatalkan penghapusan (Undo).
  Future<void> restore(Task task) async {
    if (findById(task.id) != null) return;
    await _repo.restore(task);
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
