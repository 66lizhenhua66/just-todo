import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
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
  final _focusNode = FocusNode();
  bool _showAddField = false;
  String? _selectedListId;

  @override
  void dispose() {
    _addController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String? _pickDefaultList(List<dynamic> lists) {
    if (lists.isEmpty) return null;
    if (lists.length == 1) return lists.first.id;
    return _selectedListId ?? lists.first.id;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final tasksAsync = ref.watch(todayTasksProvider);
    final listsAsync = ref.watch(taskListsProvider);
    final lists = listsAsync.valueOrNull ?? [];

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
          _buildAddBar(l, lists),
        ],
      ),
    );
  }

  Widget _buildAddBar(AppLocalizations l, List<dynamic> lists) {
    if (lists.isEmpty) {
      return const SizedBox.shrink();
    }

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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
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
                          onSubmitted: (_) => _submitTask(lists),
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
                  if (lists.length > 1)
                    Container(
                      padding: const EdgeInsets.only(left: 44, bottom: 8),
                      child: Row(
                        children: [
                          Icon(Icons.folder_outlined, size: 16, color: Theme.of(context).textTheme.bodySmall?.color),
                          const SizedBox(width: 4),
                          DropdownButton<String>(
                            value: _pickDefaultList(lists),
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

  void _submitTask(List<dynamic> lists) {
    final text = _addController.text.trim();
    if (text.isEmpty) return;
    final listId = _pickDefaultList(lists);
    if (listId == null) return;
    final today = DateTime.now();
    final dueDate = DateTime(today.year, today.month, today.day);
    ref.read(taskRepositoryProvider).createTask(
      listId: listId, title: text, dueDate: dueDate);
    _addController.clear();
    _focusNode.requestFocus();
  }
}
