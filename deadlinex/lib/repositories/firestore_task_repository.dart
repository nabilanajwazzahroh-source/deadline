import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task.dart';
import '../utils/date_helper.dart';
import 'task_repository.dart';

/// Seluruh akses Firestore ada di sini: users/{uid}/tugas/{id}.
class FirestoreTaskRepository implements TaskRepository {
  FirestoreTaskRepository(String uid, {FirebaseFirestore? firestore})
      : _koleksi = (firestore ?? FirebaseFirestore.instance)
      .collection('users')
      .doc(uid)
      .collection('tugas');

  final CollectionReference<Map<String, dynamic>> _koleksi;

  /// Saat offline, Future tulis Firestore baru selesai setelah server
  /// menjawab. Batas waktu mencegah layar menggantung; data tetap
  /// tersimpan di cache lokal dan disinkronkan otomatis.
  static const Duration _batas = Duration(seconds: 8);

  Task _dariDokumen(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    // createdAt bisa null sesaat pada tulis lokal (serverTimestamp tertunda).
    final dibuat = (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
    final tenggat = (m['deadline'] as Timestamp?)?.toDate() ?? DateTime.now();
    return Task(
      id: d.id,
      title: (m['title'] as String?) ?? '',
      course: (m['course'] as String?) ?? '',
      deadline: DateHelper.onlyDate(tenggat),
      note: (m['note'] as String?) ?? '',
      isDone: (m['isDone'] as bool?) ?? false,
      createdAt: dibuat,
    );
  }

  // READ (real time)
  @override
  Stream<List<Task>> watch() => _koleksi
      .snapshots()
      .map((s) => s.docs.map(_dariDokumen).toList(growable: false));

  // CREATE
  @override
  Future<void> add({
    required String title,
    required String course,
    required DateTime deadline,
    required String note,
  }) =>
      _koleksi.add({
        'title': title,
        'course': course,
        'deadline': Timestamp.fromDate(deadline),
        'note': note,
        'isDone': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }).timeout(_batas);

  // UPDATE
  @override
  Future<void> update(
      String id, {
        required String title,
        required String course,
        required DateTime deadline,
        required String note,
      }) =>
      _koleksi.doc(id).update({
        'title': title,
        'course': course,
        'deadline': Timestamp.fromDate(deadline),
        'note': note,
        'updatedAt': FieldValue.serverTimestamp(),
      }).timeout(_batas);

  @override
  Future<void> setDone(String id, bool isDone) => _koleksi.doc(id).update({
    'isDone': isDone,
    'updatedAt': FieldValue.serverTimestamp(),
  }).timeout(_batas);

  // DELETE
  @override
  Future<void> delete(String id) =>
      _koleksi.doc(id).delete().timeout(_batas);

  @override
  Future<void> restore(Task task) => _koleksi.doc(task.id).set({
    'title': task.title,
    'course': task.course,
    'deadline': Timestamp.fromDate(task.deadline),
    'note': task.note,
    'isDone': task.isDone,
    'createdAt': Timestamp.fromDate(task.createdAt),
    'updatedAt': FieldValue.serverTimestamp(),
  }).timeout(_batas);
}
