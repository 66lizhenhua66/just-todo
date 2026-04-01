class Tag {
  final String id;
  final String name;
  final int? color;

  const Tag({required this.id, required this.name, this.color});

  Tag copyWith({String? name, int? color}) {
    return Tag(id: id, name: name ?? this.name, color: color ?? this.color);
  }
}
