import 'package:just_todo/domain/entities/task_list.dart';

abstract class TaskListRepository {
  Future<List<TaskList>> getAllLists();
  Stream<List<TaskList>> watchAllLists();
  Future<TaskList> createList(String name, {int? themeColor, String? backgroundImage});
  Future<TaskList> updateList(TaskList list);
  Future<void> deleteList(String id);
}
