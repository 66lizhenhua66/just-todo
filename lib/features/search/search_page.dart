import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/domain/providers/task_provider.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: '搜索任务...'),
          onChanged: (value) => setState(() => _query = value),
        ),
      ),
      body: _query.isEmpty
        ? const Center(child: Text('输入关键词搜索任务'))
        : _buildResults(),
    );
  }

  Widget _buildResults() {
    final resultsAsync = ref.watch(searchTasksProvider(_query));
    return resultsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (tasks) {
        if (tasks.isEmpty) return const Center(child: Text('没有找到匹配的任务'));
        return ListView.builder(
          itemCount: tasks.length,
          itemBuilder: (_, i) => ListTile(
            leading: Icon(tasks[i].isCompleted ? Icons.check_circle : Icons.circle_outlined),
            title: Text(tasks[i].title),
            subtitle: tasks[i].dueDate != null
              ? Text('${tasks[i].dueDate!.month}/${tasks[i].dueDate!.day}')
              : null,
            onTap: () {},
          ),
        );
      },
    );
  }
}
