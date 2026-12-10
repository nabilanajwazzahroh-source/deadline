import 'package:flutter/material.dart';

import '../controllers/task_controller.dart';
import '../models/task.dart';
import '../utils/date_helper.dart';
import '../utils/validators.dart';
import '../widgets/guarded.dart';

/// Formulir tambah / edit tugas. Jika [task] != null berarti mode edit.
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, required this.controller, this.task});

  final TaskController controller;
  final Task? task;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _course;
  late final TextEditingController _note;
  DateTime? _deadline;
  bool _submitted = false;
  bool _saving = false;

  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _title = TextEditingController(text: t?.title ?? '');
    _course = TextEditingController(text: t?.course ?? '');
    _note = TextEditingController(text: t?.note ?? '');
    _deadline = t?.deadline;
  }

  @override
  void dispose() {
    _title.dispose();
    _course.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateHelper.today();
    final initial = _deadline ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: _isEdit && initial.isBefore(today) ? initial : today,
      lastDate: DateTime(today.year + 5),
      helpText: 'Pilih tanggal deadline',
    );
    if (picked != null) setState(() => _deadline = DateHelper.onlyDate(picked));
  }

  Future<void> _save() async {
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    if (Validators.deadline(_deadline, allowPast: _isEdit) != null) return;

    setState(() => _saving = true);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await runGuarded(messenger, () {
      if (_isEdit) {
        return widget.controller.update(
          widget.task!.id,
          title: _title.text,
          course: _course.text,
          deadline: _deadline!,
          note: _note.text,
        );
      }
      return widget.controller.add(
        title: _title.text,
        course: _course.text,
        deadline: _deadline!,
        note: _note.text,
      );
    });
    if (!mounted) return;
    if (!ok) {
      setState(() => _saving = false);
      return;
    }
    nav.pop();
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(_isEdit ? 'Perubahan disimpan' : 'Tugas ditambahkan'),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final deadlineError =
    _submitted ? Validators.deadline(_deadline, allowPast: _isEdit) : null;
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Tugas' : 'Tambah Tugas')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _title,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nama tugas *',
                  prefixIcon: Icon(Icons.assignment_outlined),
                ),
                validator: Validators.title,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _course,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Mata kuliah *',
                  prefixIcon: Icon(Icons.menu_book_outlined),
                ),
                validator: Validators.course,
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Tanggal deadline *',
                    prefixIcon: const Icon(Icons.event),
                    errorText: deadlineError,
                  ),
                  child: Text(_deadline == null
                      ? 'Ketuk untuk memilih tanggal'
                      : DateHelper.format(_deadline!)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _note,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  prefixIcon: Icon(Icons.notes),
                  alignLabelWithHint: true,
                ),
                validator: Validators.note,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save),
                label: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Tugas'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
