import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_todo/data/database/app_database.dart';
import 'package:just_todo/data/repositories/local/local_tag_repository.dart';
import 'package:just_todo/data/repositories/local/local_task_list_repository.dart';
import 'package:just_todo/data/repositories/local/local_task_repository.dart';

void main() {
  late AppDatabase db;
  late LocalTaskListRepository listRepo;
  late LocalTaskRepository taskRepo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    listRepo = LocalTaskListRepository(db);
    taskRepo = LocalTaskRepository(db);
  });

  tearDown(() => db.close());

  test('create list → add task → complete task → verify state', () async {
    // 1. Create list
    final list = await listRepo.createList('购物清单');
    expect(list.name, '购物清单');

    // 2. Add task
    final task = await taskRepo.createTask(listId: list.id, title: '买牛奶');
    expect(task.title, '买牛奶');
    expect(task.isCompleted, false);

    // 3. Complete task
    await taskRepo.completeTask(task.id);
    final completed = await taskRepo.getTaskById(task.id);
    expect(completed!.isCompleted, true);
    expect(completed.completedAt, isNotNull);

    // 4. Verify list still has the task
    final tasks = await taskRepo.watchTasksByList(list.id).first;
    expect(tasks.length, 1);
    expect(tasks.first.isCompleted, true);
  });
}
