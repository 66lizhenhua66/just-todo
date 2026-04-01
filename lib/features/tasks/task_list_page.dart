import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_todo/domain/providers/task_list_provider.dart';
import 'package:just_todo/domain/providers/task_provider.dart';
import 'package:just_todo/features/tasks/task_list_item.dart';
import 'package:just_todo/shared/widgets/empty_state.dart';

class TaskListPage extends ConsumerStatefulWidget {
  final String listId;

  const TaskListPage({super.key, required this.listId});

  @override
  ConsumerState<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends ConsumerState<TaskListPage> {
  final _addController = TextEditingController();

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
    final listAsync = ref.watch(taskListsProvider);
    final tasksAsync = ref.watch(tasksByListProvider(widget.listId));

    final listName = listAsync.whenData((lists) {
      try {
        return lists.firstWhere((item) => item.id == widget.listId).name;
      } catch (_) {
        return '';
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(listName.valueOrNull ?? '')),
      body: Column(
        children: [
          Expanded(
            child: tasksAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.red))),
              data: (tasks) {
                final active = tasks.where((t) => !t.isCompleted).toList();
                final completed = tasks.where((t) => t.isCompleted).toList();

                if (active.isEmpty && completed.isEmpty) {
                  return const Center(
                    child: EmptyState(icon: Icons.check_circle_outline, text: '暂无任务'),
                  );
                }

                return ListView(
                  children: [
                    ...active.map((task) => TaskListItem(
                      task: task,
                      onTap: () => _openTask(task.id),
                      onComplete: () => ref.read(taskRepositoryProvider).completeTask(task.id),
                      onDelete: () => ref.read(taskRepositoryProvider).deleteTask(task.id),
                    )),
                    if (completed.isNotEmpty) ...[
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text('${l.completed} (${completed.length})',
                          style: Theme.of(context).textTheme.titleSmall),
                      ),
                      ...completed.map((task) => TaskListItem(
                        task: task,
                        onTap: () => _openTask(task.id),
                        onDelete: () => ref.read(taskRepositoryProvider).deleteTask(task.id),
                      )),
                    ],
                  ],
                );
              },
            ),
          ),
          // 常驻输入框
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow.withOpacity(0.95),
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            const Icon(Icons.add, color: Colors.blue, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _addController,
                decoration: InputDecoration(
                  hintText: '添加任务',
                  border: InputBorder.none,
                  isDense: true,
                ),
                onSubmitted: (_) {
                  final text = _addController.text.trim();
                  if (text.isNotEmpty) {
                    ref.read(taskRepositoryProvider).createTask(
                      listId: widget.listId, title: text);
                    _addController.clear();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
