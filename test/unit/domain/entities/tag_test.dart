import 'package:flutter_test/flutter_test.dart';
import 'package:just_todo/domain/entities/tag.dart';

void main() {
  group('Tag', () {
    final tag = Tag(id: '1', name: 'Work');

    test('creation with required fields', () {
      expect(tag.id, '1');
      expect(tag.name, 'Work');
      expect(tag.color, isNull);
    });

    test('creation with color', () {
      final colored = Tag(id: '2', name: 'Personal', color: 0xFFFF0000);
      expect(colored.color, 0xFFFF0000);
    });

    test('copyWith preserves id', () {
      final updated = tag.copyWith(name: 'Home');
      expect(updated.id, '1');
      expect(updated.name, 'Home');
      expect(updated.color, isNull);
    });

    test('copyWith overrides color', () {
      final updated = tag.copyWith(color: 0xFF00FF00);
      expect(updated.color, 0xFF00FF00);
      expect(updated.name, 'Work');
    });

    test('copyWith overrides both fields', () {
      final updated = tag.copyWith(name: 'Urgent', color: 0xFF0000FF);
      expect(updated.name, 'Urgent');
      expect(updated.color, 0xFF0000FF);
    });
  });
}
