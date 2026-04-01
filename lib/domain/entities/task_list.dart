class TaskList {
  final String id;
  final String name;
  final int? themeColor;
  final String? backgroundImage;
  final int sortOrder;
  final bool isHidden;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? ownerId;
  final String? organizationId;

  const TaskList({
    required this.id,
    required this.name,
    this.themeColor,
    this.backgroundImage,
    required this.sortOrder,
    this.isHidden = false,
    required this.createdAt,
    required this.updatedAt,
    this.ownerId,
    this.organizationId,
  });

  TaskList copyWith({
    String? name,
    int? themeColor,
    String? backgroundImage,
    int? sortOrder,
    bool? isHidden,
    DateTime? updatedAt,
    String? ownerId,
    String? organizationId,
  }) {
    return TaskList(
      id: id,
      name: name ?? this.name,
      themeColor: themeColor ?? this.themeColor,
      backgroundImage: backgroundImage ?? this.backgroundImage,
      sortOrder: sortOrder ?? this.sortOrder,
      isHidden: isHidden ?? this.isHidden,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      ownerId: ownerId ?? this.ownerId,
      organizationId: organizationId ?? this.organizationId,
    );
  }
}
