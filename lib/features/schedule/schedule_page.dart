import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/core/constants/system_lists.dart';
import 'package:just_todo/domain/providers/schedule_provider.dart';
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
  final _focusNode = FocusNode();
  bool _showAddField = false;

  @override
  void dispose() {
    _addController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final tasksAsync = ref.watch(todayTasksProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.myDay)),
      body: Column(
        children: [
          Expanded(
            child: tasksAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (tasks) {
                if (tasks.isEmpty && !_showAddField) {
                  return ListView(
                    padding: const EdgeInsets.only(bottom: 60),
                    children: [
                      const SizedBox(height: 80),
                      EmptyState(icon: Icons.wb_sunny_outlined, text: l.noTasksToday),
                    ],
                  );
                }
                return ListView(
                  padding: const EdgeInsets.only(bottom: 60),
                  children: tasks.map((task) => TaskListItem(
                    task: task,
                    onTap: () {},
                    onComplete: () => ref.read(taskRepositoryProvider).completeTask(task.id),
                    onDelete: () => ref.read(taskRepositoryProvider).deleteTask(task.id),
                  )).toList(),
                );
              },
            ),
          ),
          _buildAddBar(l),
        ],
      ),
    );
  }

  Widget _buildAddBar(AppLocalizations l) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow.withOpacity(0.95),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: _showAddField
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.add, color: Colors.blue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _addController,
                      focusNode: _focusNode,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: l.taskName,
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => _submitTask(),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () {
                      _addController.clear();
                      setState(() => _showAddField = false);
                    },
                  ),
                ],
              ),
            )
          : ListTile(
              leading: const Icon(Icons.add, color: Colors.blue),
              title: Text(l.addTask, style: const TextStyle(color: Colors.blue)),
              dense: true,
              onTap: () {
                setState(() => _showAddField = true);
                Future.microtask(() => _focusNode.requestFocus());
              },
            ),
    );
  }

  void _submitTask() {
    final text = _addController.text.trim();
    if (text.isEmpty) return;
    ref.read(taskRepositoryProvider).createTask(
      listId: SystemLists.myDayId, title: text);
    _addController.clear();
    _focusNode.requestFocus();
  }
}
