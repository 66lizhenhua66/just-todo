import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/data/repositories/local/local_task_list_repository.dart';
import 'package:just_todo/data/repositories/task_list_repository.dart';
import 'package:just_todo/domain/entities/task_list.dart';
import 'database_provider.dart';

final taskListRepositoryProvider = Provider<TaskListRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return LocalTaskListRepository(db);
});

final taskListsProvider = StreamProvider<List<TaskList>>((ref) {
  final repo = ref.watch(taskListRepositoryProvider);
  return repo.watchAllLists();
});

final createListProvider = FutureProvider.family<TaskList, String>((ref, name) {
  final repo = ref.watch(taskListRepositoryProvider);
  return repo.createList(name);
});
