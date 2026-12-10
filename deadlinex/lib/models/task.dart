/// Model data satu tugas perkuliahan.
class Task {
  final String id;
  final String title;
  final String course;
  final DateTime deadline; // hanya tanggal (jam 00:00)
  final String note;
  final bool isDone;
  final DateTime createdAt;

  const Task({
    required this.id,
    required this.title,
    required this.course,
    required this.deadline,
    this.note = '',
    this.isDone = false,
    required this.createdAt,
  });

  Task copyWith({
    String? title,
    String? course,
    DateTime? deadline,
    String? note,
    bool? isDone,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      course: course ?? this.course,
      deadline: deadline ?? this.deadline,
      note: note ?? this.note,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'course': course,
    'deadline': deadline.toIso8601String(),
    'note': note,
    'isDone': isDone,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'] as String,
    title: json['title'] as String,
    course: json['course'] as String,
    deadline: DateTime.parse(json['deadline'] as String),
    note: (json['note'] as String?) ?? '',
    isDone: (json['isDone'] as bool?) ?? false,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
