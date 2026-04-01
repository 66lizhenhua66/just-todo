import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/domain/providers/schedule_provider.dart';
import 'package:just_todo/domain/providers/task_provider.dart';
import 'package:just_todo/features/tasks/task_list_item.dart';
import 'package:just_todo/shared/widgets/empty_state.dart';

class SchedulePage extends ConsumerWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final tasksAsync = ref.watch(todayTasksProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.myDay)),
      body: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (tasks) {
          if (tasks.isEmpty) {
            return EmptyState(icon: Icons.wb_sunny_outlined, text: l.noTasksToday);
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
