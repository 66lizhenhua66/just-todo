import 'repeat_rule.dart';

class Task {
  final String id;
  final String listId;
  final String title;
  final String? note;
  final DateTime? dueDate;
  final DateTime? reminderAt;
  final RepeatRule? repeatRule;
  final int priority;
  final bool isCompleted;
  final DateTime? completedAt;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? ownerId;
  final String? organizationId;

  const Task({
    required this.id,
    required this.listId,
    required this.title,
    this.note,
    this.dueDate,
    this.reminderAt,
    this.repeatRule,
    this.priority = 0,
    this.isCompleted = false,
    this.completedAt,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    this.ownerId,
    this.organizationId,
  });

  bool get isImportant => priority == 1;

  Task copyWith({
    String? title,
    String? note,
    DateTime? dueDate,
    DateTime? reminderAt,
    RepeatRule? repeatRule,
    int? priority,
    bool? isCompleted,
    DateTime? completedAt,
    int? sortOrder,
    DateTime? updatedAt,
    String? ownerId,
    String? organizationId,
  }) {
    return Task(
      id: id,
      listId: listId,
      title: title ?? this.title,
      note: note ?? this.note,
      dueDate: dueDate ?? this.dueDate,
      reminderAt: reminderAt ?? this.reminderAt,
      repeatRule: repeatRule ?? this.repeatRule,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      ownerId: ownerId ?? this.ownerId,
      organizationId: organizationId ?? this.organizationId,
    );
  }
}
