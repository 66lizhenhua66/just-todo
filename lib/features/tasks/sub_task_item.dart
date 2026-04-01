import 'package:flutter/material.dart';

class SubTaskItem extends StatelessWidget {
  final String title;
  final bool isCompleted;
  final ValueChanged<bool> onChanged;

  const SubTaskItem({
    super.key,
    required this.title,
    required this.isCompleted,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      value: isCompleted,
      title: Text(title),
      controlAffinity: ListTileControlAffinity.leading,
      onChanged: (v) => onChanged(v ?? false),
    );
  }
}
