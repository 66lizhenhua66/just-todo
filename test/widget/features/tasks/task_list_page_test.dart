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
import 'package:just_todo/features/tasks/task_list_page.dart';

import '../../../helpers/test_app.dart';

/// Helper to run widget tests with drift in-memory database.
/// Pumps an empty widget at the end to clean up the ProviderScope
/// before closing the database (avoids drift timer pending issue).
Future<void> testWithDb(
  WidgetTester tester,
  Future<void> Function(AppDatabase db, String listId) body,
) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final listRepo = LocalTaskListRepository(db);
  final taskRepo = LocalTaskRepository(db);
  final list = await listRepo.createList('Test List');
  final listId = list.id;
  await taskRepo.createTask(listId: listId, title: 'Task 1');
  await taskRepo.createTask(listId: listId, title: 'Task 2');

  await body(db, listId);

  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  await db.close();
}

void main() {
  testWidgets('displays task list', (tester) async {
    await testWithDb(tester, (db, listId) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: TestApp(child: TaskListPage(listId: listId)),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Task 1'), findsOneWidget);
      expect(find.text('Task 2'), findsOneWidget);
    });
  });

  testWidgets('tap add button shows dialog', (tester) async {
    await testWithDb(tester, (db, listId) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: TestApp(child: TaskListPage(listId: listId)),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });
  });

  testWidgets('create task from dialog', (tester) async {
    await testWithDb(tester, (db, listId) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: TestApp(child: TaskListPage(listId: listId)),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'New Task');
      await tester.tap(find.widgetWithText(FilledButton, '添加'));
      await tester.pumpAndSettle();
      expect(find.text('New Task'), findsOneWidget);
    });
  });

  testWidgets('complete task via checkbox', (tester) async {
    await testWithDb(tester, (db, listId) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: TestApp(child: TaskListPage(listId: listId)),
      ));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.circle_outlined), findsNWidgets(2));
      await tester.tap(find.byIcon(Icons.circle_outlined).first);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.byIcon(Icons.circle_outlined), findsOneWidget);
    });
  });
}
