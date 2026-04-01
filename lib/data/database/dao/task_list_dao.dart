import 'package:drift/drift.dart';
import '../app_database.dart';

part 'task_list_dao.g.dart';

@DriftAccessor(tables: [TaskLists])
class TaskListDao extends DatabaseAccessor<AppDatabase> with _$TaskListDaoMixin {
  TaskListDao(super.db);

  Future<List<TaskList>> getAllLists() => (select(taskLists)
    ..where((t) => t.isHidden.equals(false))
    ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
    .get();

  Stream<List<TaskList>> watchAllLists() => (select(taskLists)
    ..where((t) => t.isHidden.equals(false))
    ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
    .watch();

  Future<TaskList> insertList(TaskListsCompanion list) =>
      into(taskLists).insertReturning(list);

  Future<bool> updateList(TaskListsCompanion list) =>
      update(taskLists).replace(list);

  Future<int> deleteList(String id) =>
      (delete(taskLists)..where((t) => t.id.equals(id))).go();

  Future<int> getMaxSortOrder() async {
    final result = await customSelect(
      'SELECT COALESCE(MAX(sort_order), -1) as max_order FROM task_lists',
      readsFrom: {taskLists},
    ).getSingle();
    return result.read<int>('max_order');
  }
}
