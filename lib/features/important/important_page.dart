import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/core/constants/system_lists.dart';
import 'package:just_todo/domain/providers/task_provider.dart';
import 'package:just_todo/domain/entities/task.dart';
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

  @override
  void dispose() {
    _addController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('重要')),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<Task>>(
              future: _loadImportantTasks(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final tasks = snapshot.data ?? [];
                if (tasks.isEmpty && !_showAddField) {
                  return ListView(
                    padding: const EdgeInsets.only(bottom: 60),
                    children: const [
                      SizedBox(height: 80),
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
          _buildAddBar(),
        ],
      ),
    );
  }

  Future<List<Task>> _loadImportantTasks() async {
    final repo = ref.read(taskRepositoryProvider);
    final allTasks = await repo.searchTasks('');
    return allTasks.where((t) => t.isImportant && !t.isCompleted).toList();
  }

  Widget _buildAddBar() {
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
                      decoration: const InputDecoration(
                        hintText: '任务名称',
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
              title: const Text('添加任务', style: TextStyle(color: Colors.blue)),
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
      listId: SystemLists.importantId, title: text);
    _addController.clear();
    _focusNode.requestFocus();
  }
}
