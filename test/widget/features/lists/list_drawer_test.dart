import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_todo/data/database/app_database.dart';
import 'package:just_todo/data/repositories/local/local_task_list_repository.dart';
import 'package:just_todo/domain/providers/database_provider.dart';
import 'package:just_todo/domain/providers/task_list_provider.dart';
import 'package:just_todo/features/lists/list_drawer.dart';

import '../../../helpers/test_app.dart';

Future<void> testWithDb(
  WidgetTester tester,
  Future<void> Function(AppDatabase db) body,
) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final listRepo = LocalTaskListRepository(db);
  await listRepo.createList('工作');
  await listRepo.createList('个人');

  await body(db);

  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  await db.close();
}

void main() {
  testWidgets('displays default menu items', (tester) async {
    await testWithDb(tester, (db) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: TestApp(
          child: Scaffold(
            body: ListDrawer(onListSelected: (_) {}),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('我的一天'), findsOneWidget);
      expect(find.text('重要'), findsOneWidget);
      expect(find.text('已完成'), findsOneWidget);
      expect(find.text('设置'), findsOneWidget);
    });
  });

  testWidgets('displays custom lists', (tester) async {
    await testWithDb(tester, (db) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: TestApp(
          child: Scaffold(
            body: ListDrawer(onListSelected: (_) {}),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('工作'), findsOneWidget);
      expect(find.text('个人'), findsOneWidget);
      expect(find.text('我的清单'), findsOneWidget);
    });
  });

  testWidgets('tapping a list calls onListSelected', (tester) async {
    await testWithDb(tester, (db) async {
      String? selectedId;
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: TestApp(
          child: Scaffold(
            body: ListDrawer(onListSelected: (id) => selectedId = id),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('工作'));
      await tester.pump();

      expect(selectedId, isNotNull);
    });
  });
}
