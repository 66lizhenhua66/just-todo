import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_todo/data/database/app_database.dart';
import 'package:just_todo/data/repositories/local/local_tag_repository.dart';

void main() {
  late AppDatabase db;
  late LocalTagRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = LocalTagRepository(db);
  });

  tearDown(() => db.close());

  test('createTag returns a tag with id', () async {
    final tag = await repo.createTag(name: 'Work');
    expect(tag.id, isNotEmpty);
    expect(tag.name, 'Work');
    expect(tag.color, isNull);
  });

  test('createTag with color', () async {
    final tag = await repo.createTag(name: 'Urgent', color: 0xFFFF0000);
    expect(tag.color, 0xFFFF0000);
  });

  test('watchAll returns created tags', () async {
    await repo.createTag(name: 'Work');
    await repo.createTag(name: 'Personal');
    final tags = await repo.watchAll().first;
    expect(tags.length, 2);
    expect(tags.map((t) => t.name), containsAll(['Work', 'Personal']));
  });

  test('updateTag updates name and color', () async {
    final tag = await repo.createTag(name: 'Old name');
    final updated = await repo.updateTag(tag.copyWith(name: 'New name', color: 0xFF00FF00));
    expect(updated.name, 'New name');
    expect(updated.color, 0xFF00FF00);
  });

  test('deleteTag removes the tag', () async {
    final tag = await repo.createTag(name: 'Delete me');
    await repo.deleteTag(tag.id);
    final tags = await repo.watchAll().first;
    expect(tags.where((t) => t.id == tag.id), isEmpty);
  });
}
