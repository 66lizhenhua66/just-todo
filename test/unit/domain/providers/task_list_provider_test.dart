import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_todo/domain/providers/task_list_provider.dart';
import 'package:just_todo/data/repositories/task_list_repository.dart';
import 'package:just_todo/domain/entities/task_list.dart';

class FakeTaskListRepository implements TaskListRepository {
  final List<TaskList> _lists = [];

  @override
  Future<List<TaskList>> getAllLists() async => _lists;

  @override
  Stream<List<TaskList>> watchAllLists() async* {
    yield _lists;
  }

  @override
  Future<TaskList> createList(String name, {int? themeColor, String? backgroundImage}) async {
    final list = TaskList(
      id: '1',
      name: name,
      themeColor: themeColor,
      sortOrder: 0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _lists.add(list);
    return list;
  }

  @override
  Future<TaskList> updateList(TaskList list) async => list;

  @override
  Future<void> deleteList(String id) async {
    _lists.removeWhere((l) => l.id == id);
  }
}

void main() {
  test('taskListsProvider emits lists from repository', () async {
    final container = ProviderContainer(
      overrides: [taskListRepositoryProvider.overrideWithValue(FakeTaskListRepository())],
    );

    final lists = await container.read(taskListsProvider.future);
    expect(lists, isEmpty);
  });
}
