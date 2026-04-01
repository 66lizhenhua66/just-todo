import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:just_todo/core/constants/system_lists.dart';

part 'app_database.g.dart';

class TaskLists extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  IntColumn get themeColor => integer().nullable()();
  TextColumn get backgroundImage => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();
  TextColumn get ownerId => text().nullable()();
  TextColumn get organizationId => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get listId => text().references(TaskLists, #id)();
  TextColumn get title => text().withLength(min: 1, max: 500)();
  TextColumn get note => text().nullable()();
  IntColumn get dueDate => integer().nullable()();
  IntColumn get reminderAt => integer().nullable()();
  TextColumn get repeatRule => text().nullable()();
  IntColumn get priority => integer().withDefault(const Constant(0))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  IntColumn get completedAt => integer().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get ownerId => text().nullable()();
  TextColumn get organizationId => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class SubTasks extends Table {
  TextColumn get id => text()();
  TextColumn get taskId => text().references(Tasks, #id)();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class Tags extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 50).unique()();
  TextColumn get ownerId => text().nullable()();
  TextColumn get organizationId => text().nullable()();
  IntColumn get color => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class TaskTags extends Table {
  TextColumn get taskId => text().references(Tasks, #id)();
  TextColumn get tagId => text().references(Tags, #id)();

  @override
  Set<Column> get primaryKey => {taskId, tagId};
}

@DriftDatabase(tables: [TaskLists, Tasks, SubTasks, Tags, TaskTags])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection()) {
    // Ensure system lists exist after DB is opened
  }

  AppDatabase.forTesting(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _ensureSystemLists();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.addColumn(taskLists, taskLists.isHidden);
        await _ensureSystemLists();
      }
      if (from < 3) {
        await m.addColumn(taskLists, taskLists.ownerId);
        await m.addColumn(taskLists, taskLists.organizationId);
        await m.addColumn(tasks, tasks.ownerId);
        await m.addColumn(tasks, tasks.organizationId);
        await m.addColumn(tags, tags.ownerId);
        await m.addColumn(tags, tags.organizationId);
      }
    },
  );

  Future<void> _ensureSystemLists() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    for (final entry in [
      (SystemLists.myDayId, '我的一天'),
      (SystemLists.importantId, '重要'),
    ]) {
      final exists = await (select(taskLists)..where((t) => t.id.equals(entry.$1))).getSingleOrNull();
      if (exists == null) {
        await into(taskLists).insert(TaskListsCompanion.insert(
          id: entry.$1,
          name: entry.$2,
          isHidden: const Value(true),
          sortOrder: const Value(-1),
          createdAt: now,
          updatedAt: now,
        ));
      }
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'just_todo.db'));
    return NativeDatabase(file);
  });
}
