import 'package:flutter/material.dart';

/// 显示日期时间选择器，返回组合的 DateTime
Future<DateTime?> showDateTimePicker({
  required BuildContext context,
  required DateTime initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) async {
  final date = await showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate ?? DateTime(2020),
    lastDate: lastDate ?? DateTime(2030),
  );
  if (date == null) return null;

  if (!context.mounted) return date;

  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initialDate),
  );
  if (time == null) return date;

  return DateTime(date.year, date.month, date.day, time.hour, time.minute);
}
