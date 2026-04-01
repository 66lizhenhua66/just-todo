enum RepeatType { daily, weekly, monthly, yearly }

class RepeatRule {
  final RepeatType type;
  final int interval;
  final DateTime? endDate;

  const RepeatRule({
    required this.type,
    this.interval = 1,
    this.endDate,
  });

  DateTime nextDate(DateTime current) {
    switch (type) {
      case RepeatType.daily:
        return DateTime(current.year, current.month, current.day + interval);
      case RepeatType.weekly:
        return DateTime(current.year, current.month, current.day + 7 * interval);
      case RepeatType.monthly:
        return DateTime(current.year, current.month + interval, current.day);
      case RepeatType.yearly:
        return DateTime(current.year + interval, current.month, current.day);
    }
  }

  bool get hasEndDate => endDate != null;

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'interval': interval,
    if (endDate != null) 'endDate': endDate!.toIso8601String(),
  };

  factory RepeatRule.fromJson(Map<String, dynamic> json) => RepeatRule(
    type: RepeatType.values.firstWhere((e) => e.name == json['type']),
    interval: json['interval'] as int? ?? 1,
    endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
  );
}
