import 'package:flutter_test/flutter_test.dart';
import 'package:just_todo/domain/entities/task.dart';

void main() {
  group('Task', () {
    final now = DateTime(2026, 1, 1);
    final task = Task(
      id: '1',
      listId: 'list-1',
      title: 'Test task',
      priority: 0,
      sortOrder: 0,
      createdAt: now,
      updatedAt: now,
    );

    test('creation with required fields', () {
      expect(task.id, '1');
      expect(task.listId, 'list-1');
      expect(task.title, 'Test task');
      expect(task.priority, 0);
      expect(task.isCompleted, false);
      expect(task.note, isNull);
      expect(task.dueDate, isNull);
      expect(task.reminderAt, isNull);
      expect(task.repeatRule, isNull);
      expect(task.completedAt, isNull);
      expect(task.sortOrder, 0);
      expect(task.createdAt, now);
      expect(task.updatedAt, now);
    });

    test('isImportant returns true when priority is 1', () {
      final important = task.copyWith(priority: 1);
      expect(important.isImportant, true);
    });

    test('isImportant returns false when priority is 0', () {
      expect(task.isImportant, false);
    });

    test('copyWith preserves id and listId', () {
      final updated = task.copyWith(title: 'Updated');
      expect(updated.id, '1');
      expect(updated.listId, 'list-1');
      expect(updated.title, 'Updated');
    });

    test('copyWith overrides fields', () {
      final dueDate = DateTime(2026, 6, 15);
      final updated = task.copyWith(
        title: 'New title',
        note: 'Some note',
        dueDate: dueDate,
        priority: 1,
        isCompleted: true,
        completedAt: DateTime(2026, 6, 15, 10),
        sortOrder: 5,
      );
      expect(updated.title, 'New title');
      expect(updated.note, 'Some note');
      expect(updated.dueDate, dueDate);
      expect(updated.priority, 1);
      expect(updated.isCompleted, true);
      expect(updated.completedAt, isNotNull);
      expect(updated.sortOrder, 5);
    });

    test('creation with all optional fields', () {
      final full = Task(
        id: '2',
        listId: 'list-1',
        title: 'Full task',
        note: 'A note',
        dueDate: DateTime(2026, 3, 1),
        reminderAt: DateTime(2026, 2, 28),
        priority: 1,
        isCompleted: true,
        completedAt: DateTime(2026, 3, 1),
        sortOrder: 2,
        createdAt: now,
        updatedAt: now,
      );
      expect(full.note, 'A note');
      expect(full.isCompleted, true);
      expect(full.isImportant, true);
    });
  });
}
