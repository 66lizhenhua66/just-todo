import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_todo/data/database/app_database.dart';
import 'package:just_todo/data/repositories/local/local_task_list_repository.dart';
import 'package:just_todo/data/repositories/local/local_task_repository.dart';
import 'package:just_todo/domain/providers/database_provider.dart';
import 'package:just_todo/domain/providers/task_list_provider.dart';
import 'package:just_todo/domain/providers/task_provider.dart';
import 'package:just_todo/features/schedule/schedule_page.dart';

import '../../../helpers/test_app.dart';

Future<void> testWithDb(
  WidgetTester tester,
  Future<void> Function(AppDatabase db) body,
) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final listRepo = LocalTaskListRepository(db);
  final taskRepo = LocalTaskRepository(db);
  final list = await listRepo.createList('Test');
  final task = await taskRepo.createTask(listId: list.id, title: 'Today task');
  await taskRepo.updateTask(
    task.copyWith(dueDate: DateTime.now().add(const Duration(hours: 1))),
  );

  await body(db);

  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  await db.close();
}

void main() {
  testWidgets('displays today tasks', (tester) async {
    await testWithDb(tester, (db) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const TestApp(child: SchedulePage()),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Today task'), findsOneWidget);
    });
  });
}
