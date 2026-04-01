import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/domain/entities/task.dart';
import 'package:just_todo/domain/providers/task_provider.dart';
import 'sub_task_list.dart';
import 'note_editor.dart';

class TaskDetailPage extends ConsumerStatefulWidget {
  final String taskId;

  const TaskDetailPage({super.key, required this.taskId});

  @override
  ConsumerState<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends ConsumerState<TaskDetailPage> {
  Task? _task;

  @override
  void initState() {
    super.initState();
    _loadTask();
  }

  Future<void> _loadTask() async {
    // 简化：通过搜索查找，后续优化
  }

  @override
  Widget build(BuildContext context) {
    if (_task == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final task = _task!;
    return Scaffold(
      appBar: AppBar(title: const Text('任务详情')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: TextEditingController(text: task.title),
            decoration: const InputDecoration(labelText: '任务名称'),
            onSubmitted: (value) {
              ref.read(taskRepositoryProvider).updateTask(task.copyWith(title: value));
            },
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: Text(task.dueDate != null ? _formatDate(task.dueDate!) : '添加截止日期'),
            onTap: () => _pickDate(context, task),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: Text(task.reminderAt != null ? '已设置提醒' : '添加提醒'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.repeat),
            title: Text(task.repeatRule != null ? '已设置重复' : '重复'),
            onTap: () {},
          ),
          const Divider(),
          const Text('备注', style: TextStyle(fontWeight: FontWeight.bold)),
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
  }

  Future<void> _pickDate(BuildContext context, Task task) async {
    final date = await showDatePicker(
      context: context,
      initialDate: task.dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date != null) {
      ref.read(taskRepositoryProvider).updateTask(task.copyWith(dueDate: date));
      setState(() => _task = task.copyWith(dueDate: date));
    }
  }

  String _formatDate(DateTime date) => '${date.year}年${date.month}月${date.day}日';
}
