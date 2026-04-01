import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/domain/entities/sub_task.dart';
import 'package:just_todo/domain/providers/task_provider.dart';

class SubTaskList extends ConsumerStatefulWidget {
  final String taskId;
  const SubTaskList({super.key, required this.taskId});

  @override
  ConsumerState<SubTaskList> createState() => _SubTaskListState();
}

class _SubTaskListState extends ConsumerState<SubTaskList> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subTasksAsync = ref.watch(
      StreamProvider<List<SubTask>>((ref) =>
        ref.read(taskRepositoryProvider).watchSubTasks(widget.taskId)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('子任务', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        subTasksAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
          data: (subTasks) => Column(
            children: subTasks.map((st) => CheckboxListTile(
              value: st.isCompleted,
              title: Text(st.title),
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (_) => ref.read(taskRepositoryProvider).updateSubTask(
                st.copyWith(isCompleted: !st.isCompleted)),
            )).toList(),
          ),
        ),
        TextField(
          controller: _controller,
          decoration: const InputDecoration(
            hintText: '添加子任务',
            prefixIcon: Icon(Icons.add),
          ),
          onSubmitted: (value) {
            if (value.trim().isEmpty) return;
            ref.read(taskRepositoryProvider).createSubTask(
              taskId: widget.taskId, title: value.trim());
            _controller.clear();
          },
        ),
      ],
    );
  }
}
