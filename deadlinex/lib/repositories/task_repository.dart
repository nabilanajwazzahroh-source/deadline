import '../models/task.dart';

/// Kontrak penyimpanan tugas. Implementasi nyata: Cloud Firestore.
abstract class TaskRepository {
  /// Aliran real-time seluruh tugas milik pengguna.
  Stream<List<Task>> watch();

  Future<void> add({
    required String title,
    required String course,
    required DateTime deadline,
    required String note,
  });

  Future<void> update(
      String id, {
        required String title,
        required String course,
        required DateTime deadline,
        required String note,
      });

  Future<void> setDone(String id, bool isDone);

  Future<void> delete(String id);

  /// Membuat ulang tugas dengan id yang sama (dipakai untuk Undo).
  Future<void> restore(Task task);
}
