import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/domain/providers/task_provider.dart';
import 'sub_task_list.dart';
import 'note_editor.dart';

class TaskDetailPanel extends ConsumerWidget {
  const TaskDetailPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(selectedTaskIdProvider);
    if (selectedId == null) return const SizedBox.shrink();

    final taskAsync = ref.watch(taskByIdProvider(selectedId));

    return taskAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (task) {
        if (task == null) {
          return const Center(child: Text('Task not found'));
        }
        return Column(
          children: [
            // 顶部栏：关闭按钮
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  Text(
                    task.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => ref.read(selectedTaskIdProvider.notifier).state = null,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // 详情内容
            Expanded(
              child: ListView(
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
                    title: Text(task.dueDate != null
                        ? '${task.dueDate!.month}月${task.dueDate!.day}日'
                        : '添加截止日期'),
                    onTap: () => _pickDate(context, ref, task),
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
            ),
          ],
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
}
