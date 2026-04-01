import 'package:drift/drift.dart';
import '../app_database.dart';

part 'sub_task_dao.g.dart';

@DriftAccessor(tables: [SubTasks])
class SubTaskDao extends DatabaseAccessor<AppDatabase> with _$SubTaskDaoMixin {
  SubTaskDao(super.db);

  Stream<List<SubTask>> watchByTask(String taskId) =>
    (select(subTasks)..where((t) => t.taskId.equals(taskId))
      ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).watch();

  Future<SubTask> insert(SubTasksCompanion subTask) =>
      into(subTasks).insertReturning(subTask);

  Future<bool> updateSubTask(SubTasksCompanion subTask) =>
      update(subTasks).replace(subTask);

  Future<int> deleteSubTask(String id) =>
      (delete(subTasks)..where((t) => t.id.equals(id))).go();
}
