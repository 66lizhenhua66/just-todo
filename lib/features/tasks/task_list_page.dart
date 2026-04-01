import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_todo/domain/providers/task_provider.dart';
import 'package:just_todo/domain/providers/task_list_provider.dart';
import 'package:just_todo/shared/widgets/empty_state.dart';
import 'task_list_item.dart';

class TaskListPage extends ConsumerStatefulWidget {
  final String listId;

  const TaskListPage({super.key, required this.listId});

  @override
  ConsumerState<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends ConsumerState<TaskListPage> {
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
      body: Stack(
        children: [
          // Main content
          tasksAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Center(child: Text('Error: $e', style: const TextStyle(color: Colors.red))),
            data: (tasks) {
              final active = tasks.where((t) => !t.isCompleted).toList();
              final completed = tasks.where((t) => t.isCompleted).toList();

              if (active.isEmpty && completed.isEmpty) {
                return ListView(
                  padding: const EdgeInsets.only(bottom: 60),
                  children: const [
                    SizedBox(height: 100),
                    EmptyState(icon: Icons.check_circle_outline, text: '暂无任务'),
                  ],
                );
              }

              return ListView(
                padding: const EdgeInsets.only(bottom: 60),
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

          // Floating add bar
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: _buildFloatingAddBar(l),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingAddBar(AppLocalizations l) {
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
    if (text.isNotEmpty) {
      ref.read(taskRepositoryProvider).createTask(
        listId: widget.listId, title: text);
    }
    _addController.clear();
    _focusNode.requestFocus();
  }
}
