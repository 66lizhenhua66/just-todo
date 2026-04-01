import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/domain/providers/schedule_provider.dart';
import 'package:just_todo/domain/providers/task_provider.dart';
import 'package:just_todo/features/tasks/task_list_item.dart';

class SchedulePage extends ConsumerWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(todayTasksProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('我的一天')),
      body: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (tasks) {
          if (tasks.isEmpty) {
            return const Center(child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wb_sunny_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('今天没有待办事项', style: TextStyle(color: Colors.grey)),
              ],
            ));
          }
          return ListView(
            children: tasks.map((task) => TaskListItem(
              task: task,
              onTap: () {},
              onComplete: () => ref.read(taskRepositoryProvider).completeTask(task.id),
              onDelete: () => ref.read(taskRepositoryProvider).deleteTask(task.id),
            )).toList(),
          );
        },
      ),
    );
  }
}
