import 'package:drift/drift.dart';
import '../app_database.dart';

part 'task_tag_dao.g.dart';

@DriftAccessor(tables: [TaskTags])
class TaskTagDao extends DatabaseAccessor<AppDatabase> with _$TaskTagDaoMixin {
  TaskTagDao(super.db);

  Future<void> addTagToTask(String taskId, String tagId) =>
      into(taskTags).insert(TaskTagsCompanion(
        taskId: Value(taskId), tagId: Value(tagId)));

  Future<int> removeTagFromTask(String taskId, String tagId) =>
      (delete(taskTags)..where((t) => t.taskId.equals(taskId) & t.tagId.equals(tagId))).go();

  Stream<List<TaskTag>> watchByTask(String taskId) =>
    (select(taskTags)..where((t) => t.taskId.equals(taskId))).watch();
}
