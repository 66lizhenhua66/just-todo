import 'package:flutter_test/flutter_test.dart';
import 'package:just_todo/domain/entities/sub_task.dart';

void main() {
  group('SubTask', () {
    final subTask = SubTask(
      id: '1',
      taskId: 'task-1',
      title: 'Sub task 1',
      sortOrder: 0,
    );

    test('creation with required fields', () {
      expect(subTask.id, '1');
      expect(subTask.taskId, 'task-1');
      expect(subTask.title, 'Sub task 1');
      expect(subTask.isCompleted, false);
      expect(subTask.sortOrder, 0);
    });

    test('copyWith preserves id and taskId', () {
      final updated = subTask.copyWith(title: 'Updated sub');
      expect(updated.id, '1');
      expect(updated.taskId, 'task-1');
      expect(updated.title, 'Updated sub');
    });

    test('copyWith overrides all fields', () {
      final updated = subTask.copyWith(
        title: 'Done sub',
        isCompleted: true,
        sortOrder: 2,
      );
      expect(updated.title, 'Done sub');
      expect(updated.isCompleted, true);
      expect(updated.sortOrder, 2);
    });

    test('creation with isCompleted true', () {
      final completed = SubTask(
        id: '2', taskId: 'task-1', title: 'Done', isCompleted: true, sortOrder: 1,
      );
      expect(completed.isCompleted, true);
    });
  });
}
