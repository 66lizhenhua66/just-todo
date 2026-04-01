import 'package:drift/drift.dart';
import '../app_database.dart';

part 'task_dao.g.dart';

@DriftAccessor(tables: [Tasks])
class TaskDao extends DatabaseAccessor<AppDatabase> with _$TaskDaoMixin {
  TaskDao(super.db);

  Stream<List<Task>> watchTasksByList(String listId, {bool? completed}) {
    var query = select(tasks)..where((t) => t.listId.equals(listId));
    if (completed != null) {
      query = query..where((t) => t.isCompleted.equals(completed));
    }
    return (query..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).watch();
  }

  Stream<List<Task>> watchAllTasks() {
    return (select(tasks)..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).watch();
  }

  Stream<List<Task>> watchTasksByDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return (select(tasks)
      ..where((t) => t.dueDate.isBiggerOrEqualValue(start.millisecondsSinceEpoch)
          & t.dueDate.isSmallerThanValue(end.millisecondsSinceEpoch)))
    .watch();
  }

  Stream<List<Task>> watchImportantTasks() {
    return (select(tasks)
      ..where((t) => t.priority.isBiggerThanValue(0) & t.isCompleted.equals(false))
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
    .watch();
  }

  Stream<List<Task>> watchCompletedTasks() {
    return (select(tasks)
      ..where((t) => t.isCompleted.equals(true))
      ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]))
    .watch();
  }

  Future<List<Task>> searchTasks(String query) =>
    (select(tasks)..where((t) => t.title.like('%$query%'))).get();

  Future<Task?> getTaskById(String id) =>
    (select(tasks)..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<Task?> watchTaskById(String id) =>
    (select(tasks)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<Task> insertTask(TasksCompanion task) =>
      into(tasks).insertReturning(task);

  Future<bool> updateTask(TasksCompanion task) =>
      update(tasks).replace(task);

  Future<int> deleteTask(String id) =>
      (delete(tasks)..where((t) => t.id.equals(id))).go();

  Future<void> completeTask(String id) =>
    (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(isCompleted: Value(true), completedAt: Value(DateTime.now().millisecondsSinceEpoch)),
    );

  Future<void> uncompleteTask(String id) =>
    (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(isCompleted: Value(false), completedAt: Value(null)),
    );
}
