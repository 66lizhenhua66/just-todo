import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/domain/entities/task.dart';
import 'task_provider.dart';

final todayTasksProvider = StreamProvider<List<Task>>((ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchTasksByDate(DateTime.now());
});
