import 'package:flutter/material.dart';
import 'package:just_todo/domain/entities/repeat_rule.dart';

class RepeatRulePicker extends StatelessWidget {
  final RepeatRule? initialRule;
  final ValueChanged<RepeatRule?> onChanged;

  const RepeatRulePicker(
      {super.key, this.initialRule, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
            title: const Text('不重复'),
            onTap: () {
              onChanged(null);
              Navigator.pop(context);
            }),
        ListTile(
            title: const Text('每天'),
            onTap: () {
              onChanged(const RepeatRule(type: RepeatType.daily));
              Navigator.pop(context);
            }),
        ListTile(
            title: const Text('每周'),
            onTap: () {
              onChanged(const RepeatRule(type: RepeatType.weekly));
              Navigator.pop(context);
            }),
        ListTile(
            title: const Text('每月'),
            onTap: () {
              onChanged(const RepeatRule(type: RepeatType.monthly));
              Navigator.pop(context);
            }),
        ListTile(
            title: const Text('每年'),
            onTap: () {
              onChanged(const RepeatRule(type: RepeatType.yearly));
              Navigator.pop(context);
            }),
      ],
    );
  }
}
