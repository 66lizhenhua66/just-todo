import 'package:flutter_test/flutter_test.dart';
import 'package:just_todo/domain/entities/task_list.dart';

void main() {
  test('TaskList 创建包含所有必填字段', () {
    final list = TaskList(
      id: 'test-id',
      name: '工作',
      sortOrder: 0,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );
    expect(list.id, 'test-id');
    expect(list.name, '工作');
    expect(list.themeColor, isNull);
    expect(list.backgroundImage, isNull);
  });

  test('TaskList.copyWith 正常工作', () {
    final list = TaskList(
      id: 'test-id',
      name: '工作',
      sortOrder: 0,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );
    final copied = list.copyWith(name: '生活', themeColor: 0xFFFF0000);
    expect(copied.name, '生活');
    expect(copied.themeColor, 0xFFFF0000);
    expect(copied.id, list.id);
  });
}
