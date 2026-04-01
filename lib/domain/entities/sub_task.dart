class SubTask {
  final String id;
  final String taskId;
  final String title;
  final bool isCompleted;
  final int sortOrder;

  const SubTask({
    required this.id,
    required this.taskId,
    required this.title,
    this.isCompleted = false,
    required this.sortOrder,
  });

  SubTask copyWith({String? title, bool? isCompleted, int? sortOrder}) {
    return SubTask(
      id: id,
      taskId: taskId,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
