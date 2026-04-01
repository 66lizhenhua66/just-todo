import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/domain/entities/sub_task.dart';
import 'package:just_todo/domain/providers/task_provider.dart';
import 'sub_task_item.dart';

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
    final l = AppLocalizations.of(context)!;
    final subTasksAsync = ref.watch(
      StreamProvider<List<SubTask>>((ref) =>
        ref.read(taskRepositoryProvider).watchSubTasks(widget.taskId)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.subTasks, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        subTasksAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
          data: (subTasks) => Column(
            children: subTasks.map((st) => SubTaskItem(
              title: st.title,
              isCompleted: st.isCompleted,
              onChanged: (v) => ref.read(taskRepositoryProvider).updateSubTask(
                st.copyWith(isCompleted: v)),
            )).toList(),
          ),
        ),
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: l.addSubTask,
            prefixIcon: const Icon(Icons.add),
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
