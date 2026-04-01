import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/app.dart';

void main() {
  testWidgets('应用启动显示首页', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: JustTodoApp()));
    await tester.pumpAndSettle();
    expect(find.text('Just Todo'), findsOneWidget);
  });

  testWidgets('创建清单和任务流程', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: JustTodoApp()));
    await tester.pumpAndSettle();

    // 点击添加清单按钮
    // 输入清单名称
    // 验证清单出现
    // 点击清单
    // 添加任务
    // 验证任务出现
  });
}
