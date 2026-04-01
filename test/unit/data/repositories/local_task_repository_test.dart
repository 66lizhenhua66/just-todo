import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_todo/data/database/app_database.dart';
import 'package:just_todo/data/repositories/local/local_task_list_repository.dart';
import 'package:just_todo/data/repositories/local/local_task_repository.dart';

AppDatabase _createDb() => AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  late AppDatabase db;
  late LocalTaskRepository repo;

  setUp(() {
    db = _createDb();
    repo = LocalTaskRepository(db);
  });

  tearDown(() => db.close());

  test('createTask returns a task with id', () async {
    final list = await LocalTaskListRepository(db).createList('Test List');
    final task = await repo.createTask(listId: list.id, title: 'Buy milk');
    expect(task.id, isNotEmpty);
    expect(task.title, 'Buy milk');
    expect(task.listId, list.id);
    expect(task.isCompleted, false);
  });

  test('completeTask marks task as completed', () async {
    final list = await LocalTaskListRepository(db).createList('Test');
    final task = await repo.createTask(listId: list.id, title: 'Task');
    await repo.completeTask(task.id);
    final updated = await repo.getTaskById(task.id);
    expect(updated!.isCompleted, true);
    expect(updated.completedAt, isNotNull);
  });

  test('uncompleteTask marks task as not completed', () async {
    final list = await LocalTaskListRepository(db).createList('Test');
    final task = await repo.createTask(listId: list.id, title: 'Task');
    await repo.completeTask(task.id);
    await repo.uncompleteTask(task.id);
    final updated = await repo.getTaskById(task.id);
    expect(updated!.isCompleted, false);
    expect(updated.completedAt, isNull);
  });

  test('deleteTask removes the task', () async {
    final list = await LocalTaskListRepository(db).createList('Test');
    final task = await repo.createTask(listId: list.id, title: 'Task');
    await repo.deleteTask(task.id);
    final fetched = await repo.getTaskById(task.id);
    expect(fetched, isNull);
  });

  test('watchTasksByDate returns tasks with matching dueDate', () async {
    final list = await LocalTaskListRepository(db).createList('Test');
    final date = DateTime(2026, 4, 1, 10, 0);
    await repo.createTask(listId: list.id, title: 'Today task');
    final taskWithDate = await repo.createTask(listId: list.id, title: 'Dated task');
    await repo.updateTask(taskWithDate.copyWith(dueDate: date));

    final tasks = await repo.watchTasksByDate(DateTime(2026, 4, 1)).first;
    expect(tasks.length, 1);
    expect(tasks.first.title, 'Dated task');
  });

  test('watchTasksByList returns only tasks in that list', () async {
    final list1 = await LocalTaskListRepository(db).createList('List 1');
    final list2 = await LocalTaskListRepository(db).createList('List 2');
    await repo.createTask(listId: list1.id, title: 'Task A');
    await repo.createTask(listId: list2.id, title: 'Task B');

    final list1Tasks = await repo.watchTasksByList(list1.id).first;
    expect(list1Tasks.length, 1);
    expect(list1Tasks.first.title, 'Task A');
  });

  test('searchTasks finds matching tasks', () async {
    final list = await LocalTaskListRepository(db).createList('Test');
    await repo.createTask(listId: list.id, title: 'Buy groceries');
    await repo.createTask(listId: list.id, title: 'Walk dog');

    final results = await repo.searchTasks('Buy');
    expect(results.length, 1);
    expect(results.first.title, 'Buy groceries');
  });
}
