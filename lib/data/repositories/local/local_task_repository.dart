import 'package:drift/drift.dart';
import 'package:just_todo/data/database/app_database.dart' as db;
import 'package:just_todo/data/database/dao/task_dao.dart';
import 'package:just_todo/data/database/dao/sub_task_dao.dart';
import 'package:just_todo/data/database/dao/task_tag_dao.dart';
import 'package:just_todo/data/repositories/task_repository.dart';
import 'package:just_todo/domain/entities/task.dart';
import 'package:just_todo/domain/entities/sub_task.dart';
import 'package:just_todo/domain/entities/tag.dart';
import 'package:uuid/uuid.dart';

class LocalTaskRepository implements TaskRepository {
  final TaskDao _taskDao;
  final SubTaskDao _subTaskDao;
  final TaskTagDao _taskTagDao;
  final _uuid = const Uuid();

  LocalTaskRepository(db.AppDatabase database)
    : _taskDao = TaskDao(database),
      _subTaskDao = SubTaskDao(database),
      _taskTagDao = TaskTagDao(database);

  @override
  Stream<List<Task>> watchTasksByList(String listId, {bool? completed}) =>
    _taskDao.watchTasksByList(listId, completed: completed).map(
      (rows) => rows.map(_taskToEntity).toList());

  @override
  Stream<List<Task>> watchAllTasks() =>
    _taskDao.watchAllTasks().map(
      (rows) => rows.map(_taskToEntity).toList());

  @override
  Stream<List<Task>> watchTasksByDate(DateTime date) =>
    _taskDao.watchTasksByDate(date).map(
      (rows) => rows.map(_taskToEntity).toList());

  @override
  Stream<List<Task>> watchImportantTasks() =>
    _taskDao.watchImportantTasks().map(
      (rows) => rows.map(_taskToEntity).toList());

  @override
  Stream<List<Task>> watchCompletedTasks() =>
    _taskDao.watchCompletedTasks().map(
      (rows) => rows.map(_taskToEntity).toList());

  @override
  Future<List<Task>> searchTasks(String query) async {
    final rows = await _taskDao.searchTasks(query);
    return rows.map(_taskToEntity).toList();
  }

  @override
  Future<Task?> getTaskById(String id) async {
    final row = await _taskDao.getTaskById(id);
    return row != null ? _taskToEntity(row) : null;
  }

  @override
  Stream<Task?> watchTaskById(String id) =>
    _taskDao.watchTaskById(id).map((row) => row != null ? _taskToEntity(row) : null);

  @override
  Future<Task> createTask({
    required String listId,
    required String title,
    DateTime? dueDate,
    int priority = 0,
  }) async {
    final now = DateTime.now();
    final companion = db.TasksCompanion.insert(
      id: _uuid.v4(),
      listId: listId,
      title: title,
      createdAt: now.millisecondsSinceEpoch,
      updatedAt: now.millisecondsSinceEpoch,
      dueDate: Value(dueDate?.millisecondsSinceEpoch),
      priority: Value(priority),
    );
    final row = await _taskDao.insertTask(companion);
    return _taskToEntity(row);
  }

  @override
  Future<Task> updateTask(Task task) async {
    final companion = db.TasksCompanion(
      id: Value(task.id),
      listId: Value(task.listId),
      title: Value(task.title),
      note: Value(task.note),
      dueDate: Value(task.dueDate?.millisecondsSinceEpoch),
      reminderAt: Value(task.reminderAt?.millisecondsSinceEpoch),
      repeatRule: Value(task.repeatRule?.toJson().toString()),
      priority: Value(task.priority),
      isCompleted: Value(task.isCompleted),
      completedAt: Value(task.completedAt?.millisecondsSinceEpoch),
      sortOrder: Value(task.sortOrder),
      createdAt: Value(task.createdAt.millisecondsSinceEpoch),
      updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
    );
    await _taskDao.updateTask(companion);
    return task.copyWith(updatedAt: DateTime.now());
  }

  @override
  Future<void> deleteTask(String id) => _taskDao.deleteTask(id);

  @override
  Future<void> completeTask(String id) => _taskDao.completeTask(id);

  @override
  Future<void> uncompleteTask(String id) => _taskDao.uncompleteTask(id);

  @override
  Stream<List<SubTask>> watchSubTasks(String taskId) =>
    _subTaskDao.watchByTask(taskId).map(
      (rows) => rows.map((r) => SubTask(
        id: r.id, taskId: r.taskId, title: r.title,
        isCompleted: r.isCompleted, sortOrder: r.sortOrder)).toList());

  @override
  Future<SubTask> createSubTask({required String taskId, required String title}) async {
    final companion = db.SubTasksCompanion.insert(
      id: _uuid.v4(), taskId: taskId, title: title);
    final row = await _subTaskDao.insert(companion);
    return SubTask(id: row.id, taskId: row.taskId, title: row.title,
      isCompleted: row.isCompleted, sortOrder: row.sortOrder);
  }

  @override
  Future<void> updateSubTask(SubTask subTask) async {
    final companion = db.SubTasksCompanion(
      id: Value(subTask.id), taskId: Value(subTask.taskId),
      title: Value(subTask.title), isCompleted: Value(subTask.isCompleted),
      sortOrder: Value(subTask.sortOrder));
    await _subTaskDao.updateSubTask(companion);
  }

  @override
  Future<void> deleteSubTask(String id) => _subTaskDao.deleteSubTask(id);

  @override
  Future<void> addTagToTask(String taskId, String tagId) =>
    _taskTagDao.addTagToTask(taskId, tagId);

  @override
  Future<void> removeTagFromTask(String taskId, String tagId) =>
    _taskTagDao.removeTagFromTask(taskId, tagId);

  @override
  Stream<List<Tag>> watchTagsForTask(String taskId) =>
    _taskTagDao.watchByTask(taskId).asyncMap((taskTags) async {
      return [];
    });

  Task _taskToEntity(db.Task row) => Task(
    id: row.id, listId: row.listId, title: row.title,
    note: row.note,
    dueDate: row.dueDate != null ? DateTime.fromMillisecondsSinceEpoch(row.dueDate!) : null,
    reminderAt: row.reminderAt != null ? DateTime.fromMillisecondsSinceEpoch(row.reminderAt!) : null,
    priority: row.priority,
    isCompleted: row.isCompleted,
    completedAt: row.completedAt != null ? DateTime.fromMillisecondsSinceEpoch(row.completedAt!) : null,
    sortOrder: row.sortOrder,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
    ownerId: row.ownerId,
    organizationId: row.organizationId,
  );
}
