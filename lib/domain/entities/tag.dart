class Tag {
  final String id;
  final String name;
  final int? color;
  final String? ownerId;
  final String? organizationId;

  const Tag({required this.id, required this.name, this.color, this.ownerId, this.organizationId});

  Tag copyWith({String? name, int? color, String? ownerId, String? organizationId}) {
    return Tag(id: id, name: name ?? this.name, color: color ?? this.color, ownerId: ownerId ?? this.ownerId, organizationId: organizationId ?? this.organizationId);
  }
}
