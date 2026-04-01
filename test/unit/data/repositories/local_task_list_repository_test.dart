import 'package:flutter_test/flutter_test.dart';
import 'package:just_todo/data/database/app_database.dart';
import 'package:just_todo/data/repositories/local/local_task_list_repository.dart';
import 'package:drift/native.dart';

void main() {
  late AppDatabase db;
  late LocalTaskListRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = LocalTaskListRepository(db);
  });

  tearDown(() async => await db.close());

  test('创建并获取清单', () async {
    final list = await repo.createList('工作');
    expect(list.name, '工作');
    expect(list.sortOrder, 0);

    final lists = await repo.getAllLists();
    expect(lists.length, 1);
    expect(lists.first.name, '工作');
  });

  test('删除清单', () async {
    final list = await repo.createList('测试');
    await repo.deleteList(list.id);
    final lists = await repo.getAllLists();
    expect(lists.length, 0);
  });

  test('更新清单', () async {
    final list = await repo.createList('工作');
    final updated = await repo.updateList(list.copyWith(name: '生活'));
    expect(updated.name, '生活');
  });
}
