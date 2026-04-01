import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/data/repositories/local/local_task_repository.dart';
import 'package:just_todo/data/repositories/task_repository.dart';
import 'package:just_todo/domain/entities/task.dart';
import 'database_provider.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return LocalTaskRepository(db);
});

final tasksByListProvider = StreamProvider.family<List<Task>, String>((ref, listId) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchTasksByList(listId);
});

final allTasksProvider = StreamProvider<List<Task>>((ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchAllTasks();
});

final tasksByDateProvider = StreamProvider.family<List<Task>, DateTime>((ref, date) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchTasksByDate(date);
});

final importantTasksProvider = StreamProvider<List<Task>>((ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchImportantTasks();
});

final completedTasksProvider = StreamProvider<List<Task>>((ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchCompletedTasks();
});

final searchTasksProvider = FutureProvider.family<List<Task>, String>((ref, query) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.searchTasks(query);
});

final selectedTaskIdProvider = StateProvider<String?>((ref) => null);

final taskByIdProvider = StreamProvider.family<Task?, String>((ref, taskId) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchTaskById(taskId);
});
