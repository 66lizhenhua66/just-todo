import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_todo/domain/providers/task_provider.dart';
import 'package:just_todo/domain/providers/task_list_provider.dart';
import 'package:just_todo/shared/widgets/empty_state.dart';
import 'task_list_item.dart';

class TaskListPage extends ConsumerWidget {
  final String listId;

  const TaskListPage({super.key, required this.listId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final listAsync = ref.watch(taskListsProvider);
    final tasksAsync = ref.watch(tasksByListProvider(listId));

    final listName = listAsync.whenData((lists) =>
      lists.firstWhere((l) => l.id == listId).name);

    return Scaffold(
      appBar: AppBar(title: Text(listName.valueOrNull ?? '')),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showAddTask(context, ref),
      ),
      body: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (tasks) {
          final active = tasks.where((t) => !t.isCompleted).toList();
          final completed = tasks.where((t) => t.isCompleted).toList();

          if (active.isEmpty && completed.isEmpty) {
            return EmptyState(icon: Icons.check_circle_outline, text: l.noTasks);
          }

          return ListView(
            children: [
              ...active.map((task) => TaskListItem(
                task: task,
                onTap: () => context.push('/task/${task.id}'),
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
                  onTap: () => context.push('/task/${task.id}'),
                  onDelete: () => ref.read(taskRepositoryProvider).deleteTask(task.id),
                )),
              ],
            ],
          );
        },
      ),
    );
  }

  void _showAddTask(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l.addTask),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l.taskName),
          onSubmitted: (_) => _addTask(ref, controller),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(
            onPressed: () { _addTask(ref, controller); Navigator.pop(context); },
            child: Text(l.add),
          ),
        ],
      ),
    );
  }

  void _addTask(WidgetRef ref, TextEditingController controller) {
    if (controller.text.trim().isEmpty) return;
    ref.read(taskRepositoryProvider).createTask(
      listId: listId, title: controller.text.trim());
  }
}
