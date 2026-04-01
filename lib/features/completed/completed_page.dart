import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/domain/providers/task_provider.dart';
import 'package:just_todo/features/tasks/task_list_item.dart';
import 'package:just_todo/shared/widgets/empty_state.dart';

class CompletedPage extends ConsumerWidget {
  const CompletedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(completedTasksProvider);

    return tasksAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (tasks) {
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
  }
}
