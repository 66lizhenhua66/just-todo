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
  late LocalTagRepository tagRepo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    listRepo = LocalTaskListRepository(db);
    taskRepo = LocalTaskRepository(db);
    tagRepo = LocalTagRepository(db);
  });

  tearDown(() => db.close());

  test('task CRUD: create → read → update → delete', () async {
    final list = await listRepo.createList('Work');

    // Create
    final task = await taskRepo.createTask(listId: list.id, title: 'Original title');
    expect(task.id, isNotEmpty);

    // Read
    final fetched = await taskRepo.getTaskById(task.id);
    expect(fetched!.title, 'Original title');
    expect(fetched.isCompleted, false);

    // Update
    final updated = await taskRepo.updateTask(
      fetched.copyWith(title: 'Updated title', priority: 1),
    );
    expect(updated.title, 'Updated title');
    expect(updated.priority, 1);

    final fetchedAfterUpdate = await taskRepo.getTaskById(task.id);
    expect(fetchedAfterUpdate!.title, 'Updated title');
    expect(fetchedAfterUpdate.isImportant, true);

    // Delete
    await taskRepo.deleteTask(task.id);
    final deleted = await taskRepo.getTaskById(task.id);
    expect(deleted, isNull);
  });

  test('tag CRUD: create → read → update → delete', () async {
    // Create
    final tag = await tagRepo.createTag(name: 'Work', color: 0xFFFF0000);
    expect(tag.id, isNotEmpty);

    // Read via watchAll
    final tags = await tagRepo.watchAll().first;
    expect(tags.length, 1);
    expect(tags.first.name, 'Work');

    // Update
    final updated = await tagRepo.updateTag(tag.copyWith(name: 'Personal'));
    expect(updated.name, 'Personal');

    // Verify update
    final tagsAfterUpdate = await tagRepo.watchAll().first;
    expect(tagsAfterUpdate.first.name, 'Personal');

    // Delete
    await tagRepo.deleteTag(tag.id);
    final tagsAfterDelete = await tagRepo.watchAll().first;
    expect(tagsAfterDelete, isEmpty);
  });

  test('sub-task CRUD on a task', () async {
    final list = await listRepo.createList('Work');
    final task = await taskRepo.createTask(listId: list.id, title: 'Parent task');

    // Create sub-task
    final sub = await taskRepo.createSubTask(taskId: task.id, title: 'Sub 1');
    expect(sub.title, 'Sub 1');
    expect(sub.isCompleted, false);

    // Read sub-tasks
    final subs = await taskRepo.watchSubTasks(task.id).first;
    expect(subs.length, 1);

    // Update sub-task
    await taskRepo.updateSubTask(sub.copyWith(isCompleted: true));
    final subsAfter = await taskRepo.watchSubTasks(task.id).first;
    expect(subsAfter.first.isCompleted, true);

    // Delete sub-task
    await taskRepo.deleteSubTask(sub.id);
    final subsAfterDelete = await taskRepo.watchSubTasks(task.id).first;
    expect(subsAfterDelete, isEmpty);
  });
}
