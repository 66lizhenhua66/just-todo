import 'package:just_todo/domain/entities/task.dart';
import 'package:just_todo/domain/entities/sub_task.dart';
import 'package:just_todo/domain/entities/tag.dart';

abstract class TaskRepository {
  Stream<List<Task>> watchTasksByList(String listId, {bool? completed});
  Stream<List<Task>> watchAllTasks();
  Stream<List<Task>> watchTasksByDate(DateTime date);
  Stream<List<Task>> watchImportantTasks();
  Stream<List<Task>> watchCompletedTasks();
  Future<List<Task>> searchTasks(String query);
  Future<Task?> getTaskById(String id);
  Stream<Task?> watchTaskById(String id);
  Future<Task> createTask({
    required String listId,
    required String title,
    DateTime? dueDate,
    int priority = 0,
  });
  Future<Task> updateTask(Task task);
  Future<void> deleteTask(String id);
  Future<void> completeTask(String id);
  Future<void> uncompleteTask(String id);

  // 子任务
  Stream<List<SubTask>> watchSubTasks(String taskId);
  Future<SubTask> createSubTask({required String taskId, required String title});
  Future<void> updateSubTask(SubTask subTask);
  Future<void> deleteSubTask(String id);

  // 标签
  Future<void> addTagToTask(String taskId, String tagId);
  Future<void> removeTagFromTask(String taskId, String tagId);
  Stream<List<Tag>> watchTagsForTask(String taskId);
}
