import 'package:flutter/material.dart';
import 'package:just_todo/domain/entities/task_list.dart';

class ListDrawerItem extends StatelessWidget {
  final TaskList list;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ListDrawerItem({
    super.key,
    required this.list,
    required this.isSelected,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final color = list.themeColor != null
      ? Color(list.themeColor!)
      : Theme.of(context).colorScheme.primary;

    return ListTile(
      leading: Container(
        width: 8, height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      title: Text(list.name),
      selected: isSelected,
      onTap: onTap,
      trailing: PopupMenuButton(
        itemBuilder: (_) => [
          const PopupMenuItem(value: 'edit', child: Text('编辑')),
          const PopupMenuItem(value: 'delete', child: Text('删除')),
        ],
        onSelected: (value) {
          if (value == 'edit') onEdit();
          if (value == 'delete') onDelete();
        },
      ),
    );
  }
}
