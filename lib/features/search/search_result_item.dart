import 'package:flutter/material.dart';
import 'package:just_todo/domain/entities/task.dart';

class SearchResultItem extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;

  const SearchResultItem({super.key, required this.task, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(task.isCompleted ? Icons.check_circle : Icons.circle_outlined),
      title: Text(task.title),
      subtitle: task.dueDate != null
          ? Text('${task.dueDate!.month}/${task.dueDate!.day}')
          : null,
      onTap: onTap,
    );
  }
}
