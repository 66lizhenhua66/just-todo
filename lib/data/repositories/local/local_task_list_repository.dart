import 'package:drift/drift.dart';
import 'package:just_todo/data/database/app_database.dart' as db;
import 'package:just_todo/data/database/dao/task_list_dao.dart';
import 'package:just_todo/data/repositories/task_list_repository.dart';
import 'package:just_todo/domain/entities/task_list.dart';
import 'package:uuid/uuid.dart';

class LocalTaskListRepository implements TaskListRepository {
  final TaskListDao _dao;
  final _uuid = const Uuid();

  LocalTaskListRepository(db.AppDatabase database) : _dao = TaskListDao(database);

  @override
  Future<List<TaskList>> getAllLists() async {
    final rows = await _dao.getAllLists();
    return rows.map(_toEntity).toList();
  }

  @override
  Stream<List<TaskList>> watchAllLists() =>
    _dao.watchAllLists().map((rows) => rows.map(_toEntity).toList());

  @override
  Future<TaskList> createList(String name, {int? themeColor, String? backgroundImage}) async {
    final maxOrder = await _dao.getMaxSortOrder();
    final now = DateTime.now();
    final companion = db.TaskListsCompanion.insert(
      id: _uuid.v4(),
      name: name,
      themeColor: Value(themeColor),
      backgroundImage: Value(backgroundImage),
      sortOrder: Value(maxOrder + 1),
      createdAt: now.millisecondsSinceEpoch,
      updatedAt: now.millisecondsSinceEpoch,
    );
    final row = await _dao.insertList(companion);
    return _toEntity(row);
  }

  @override
  Future<TaskList> updateList(TaskList list) async {
    final companion = db.TaskListsCompanion(
      id: Value(list.id),
      name: Value(list.name),
      themeColor: Value(list.themeColor),
      backgroundImage: Value(list.backgroundImage),
      sortOrder: Value(list.sortOrder),
      createdAt: Value(list.createdAt.millisecondsSinceEpoch),
      updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
    );
    await _dao.updateList(companion);
    return list.copyWith(updatedAt: DateTime.now());
  }

  @override
  Future<void> deleteList(String id) => _dao.deleteList(id);

  TaskList _toEntity(db.TaskList row) => TaskList(
    id: row.id,
    name: row.name,
    themeColor: row.themeColor,
    backgroundImage: row.backgroundImage,
    sortOrder: row.sortOrder,
    isHidden: row.isHidden,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
    ownerId: row.ownerId,
    organizationId: row.organizationId,
  );
}
