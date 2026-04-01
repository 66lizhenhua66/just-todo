class TaskList {
  final String id;
  final String name;
  final int? themeColor;
  final String? backgroundImage;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TaskList({
    required this.id,
    required this.name,
    this.themeColor,
    this.backgroundImage,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });

  TaskList copyWith({
    String? name,
    int? themeColor,
    String? backgroundImage,
    int? sortOrder,
    DateTime? updatedAt,
  }) {
    return TaskList(
      id: id,
      name: name ?? this.name,
      themeColor: themeColor ?? this.themeColor,
      backgroundImage: backgroundImage ?? this.backgroundImage,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
