import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/domain/providers/schedule_provider.dart';
import 'package:just_todo/domain/providers/task_list_provider.dart';
import 'package:just_todo/domain/providers/task_provider.dart';
import 'package:just_todo/features/tasks/task_list_item.dart';
import 'package:just_todo/shared/widgets/empty_state.dart';

class SchedulePage extends ConsumerStatefulWidget {
  const SchedulePage({super.key});

  @override
  ConsumerState<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends ConsumerState<SchedulePage> {
  final _addController = TextEditingController();
  String? _selectedListId;

  void _openTask(String taskId) {
    if (MediaQuery.of(context).size.width >= 900) {
      ref.read(selectedTaskIdProvider.notifier).state = taskId;
    } else {
      context.push('/task/$taskId');
    }
  }

  @override
  void dispose() {
    _addController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final tasksAsync = ref.watch(todayTasksProvider);
    final lists = ref.watch(taskListsProvider).valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(l.myDay)),
      body: Column(
        children: [
          Expanded(
            child: tasksAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (tasks) {
                if (tasks.isEmpty) {
                  return const Center(
                    child: EmptyState(icon: Icons.wb_sunny_outlined, text: '今天没有待办事项'),
                  );
                }
                return ListView(
                  children: tasks.map((task) => TaskListItem(
                    task: task,
                    onTap: () => _openTask(task.id),
                    onComplete: () => ref.read(taskRepositoryProvider).completeTask(task.id),
                    onDelete: () => ref.read(taskRepositoryProvider).deleteTask(task.id),
                  )).toList(),
                );
              },
            ),
          ),
          _buildInputBar(lists),
        ],
      ),
    );
  }

  String? _pickList(List<dynamic> lists) {
    if (lists.isEmpty) return null;
    if (lists.length == 1) return lists.first.id;
    return _selectedListId ?? lists.first.id;
  }

  Widget _buildInputBar(List<dynamic> lists) {
    final canAdd = lists.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow.withOpacity(0.95),
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.add, color: canAdd ? Colors.blue : Colors.grey, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _addController,
                    enabled: canAdd,
                    decoration: InputDecoration(
                      hintText: canAdd ? '添加任务' : '请先创建一个清单',
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    onSubmitted: canAdd ? (_) {
                      final text = _addController.text.trim();
                      final listId = _pickList(lists);
                      if (text.isNotEmpty && listId != null) {
                        final today = DateTime.now();
                        ref.read(taskRepositoryProvider).createTask(
                          listId: listId, title: text,
                          dueDate: DateTime(today.year, today.month, today.day));
                        _addController.clear();
                      }
                    } : null,
                  ),
                ),
              ],
            ),
            if (lists.length > 1)
              Padding(
                padding: const EdgeInsets.only(left: 34, top: 2),
                child: Row(
                  children: [
                    Icon(Icons.folder_outlined, size: 14, color: Theme.of(context).hintColor),
                    const SizedBox(width: 4),
                    DropdownButton<String>(
                      value: _pickList(lists),
                      underline: const SizedBox.shrink(),
                      isDense: true,
                      style: Theme.of(context).textTheme.bodySmall,
                      items: lists.map<DropdownMenuItem<String>>((list) => DropdownMenuItem<String>(
                        value: list.id as String,
                        child: Text(list.name as String, overflow: TextOverflow.ellipsis),
                      )).toList(),
                      onChanged: (value) => setState(() => _selectedListId = value),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
