import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/domain/providers/task_list_provider.dart';
import 'package:just_todo/domain/providers/task_provider.dart';
import 'package:just_todo/features/tasks/task_list_item.dart';
import 'package:just_todo/shared/widgets/empty_state.dart';

class ImportantPage extends ConsumerStatefulWidget {
  const ImportantPage({super.key});

  @override
  ConsumerState<ImportantPage> createState() => _ImportantPageState();
}

class _ImportantPageState extends ConsumerState<ImportantPage> {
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
    final tasksAsync = ref.watch(importantTasksProvider);
    final listsAsync = ref.watch(taskListsProvider);
    final lists = listsAsync.valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('重要')),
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
                      EmptyState(icon: Icons.star_outline, text: '没有标记为重要的任务'),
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
          _buildAddBar(lists),
        ],
      ),
    );
  }

  Widget _buildAddBar(List<dynamic> lists) {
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
                          decoration: const InputDecoration(
                            hintText: '任务名称',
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
              title: const Text('添加任务', style: TextStyle(color: Colors.blue)),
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
    ref.read(taskRepositoryProvider).createTask(
      listId: listId, title: text, priority: 1);
    _addController.clear();
    _focusNode.requestFocus();
  }
}
