import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:just_todo/domain/providers/task_provider.dart';
import 'sub_task_list.dart';
import 'note_editor.dart';

class TaskDetailPage extends ConsumerWidget {
  final String taskId;

  const TaskDetailPage({super.key, required this.taskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final taskAsync = ref.watch(taskByIdProvider(taskId));

    return taskAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (task) {
        if (task == null) {
          return Scaffold(appBar: AppBar(), body: const Center(child: Text('Task not found')));
        }
        return Scaffold(
          appBar: AppBar(title: Text(l.taskDetails)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: TextEditingController(text: task.title),
                decoration: InputDecoration(labelText: l.taskName),
                onSubmitted: (value) {
                  ref.read(taskRepositoryProvider).updateTask(task.copyWith(title: value));
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(task.dueDate != null ? _formatDate(context, task.dueDate!) : l.addDueDate),
                onTap: () => _pickDate(context, ref, task),
              ),
              ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: Text(task.reminderAt != null ? l.reminderSet : l.addReminder),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.repeat),
                title: Text(task.repeatRule != null ? l.repeatSet : l.repeat),
                onTap: () {},
              ),
              const Divider(),
              Text(l.note, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              NoteEditor(
                initialNote: task.note,
                onChanged: (note) {
                  ref.read(taskRepositoryProvider).updateTask(task.copyWith(note: note));
                },
              ),
              const Divider(),
              SubTaskList(taskId: task.id),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickDate(BuildContext context, WidgetRef ref, task) async {
    final date = await showDatePicker(
      context: context,
      initialDate: task.dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date != null) {
      ref.read(taskRepositoryProvider).updateTask(task.copyWith(dueDate: date));
    }
  }

  String _formatDate(BuildContext context, DateTime date) {
    final l = AppLocalizations.of(context)!;
    return l.formatDate(date.year, date.month, date.day);
  }
}
