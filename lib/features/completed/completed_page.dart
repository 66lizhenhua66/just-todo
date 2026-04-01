import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/domain/providers/task_provider.dart';
import 'package:just_todo/domain/providers/task_list_provider.dart';
import 'package:just_todo/features/tasks/task_list_item.dart';
import 'package:just_todo/shared/widgets/empty_state.dart';

class CompletedPage extends ConsumerWidget {
  const CompletedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listsAsync = ref.watch(taskListsProvider);

    return listsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (lists) {
        // Collect completed tasks from all lists
        return FutureBuilder(
          future: _loadCompletedTasks(ref),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final tasks = snapshot.data ?? <dynamic>[];
            if (tasks.isEmpty) {
              return const EmptyState(
                icon: Icons.check_circle_outline,
                text: '没有已完成的任务',
              );
            }
            return ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (_, i) => TaskListItem(
                task: tasks[i],
                onTap: () {},
                onDelete: () => ref.read(taskRepositoryProvider).deleteTask(tasks[i].id),
              ),
            );
          },
        );
      },
    );
  }

  Future<List<dynamic>> _loadCompletedTasks(WidgetRef ref) async {
    final repo = ref.read(taskRepositoryProvider);
    // Search across all lists for completed tasks
    // For simplicity, we use an empty search that returns all tasks
    final allTasks = await repo.searchTasks('');
    return allTasks.where((t) => t.isCompleted).toList();
  }
}
