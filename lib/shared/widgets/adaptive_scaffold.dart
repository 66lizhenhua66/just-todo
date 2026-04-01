import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/domain/providers/task_provider.dart';

class AdaptiveScaffold extends ConsumerWidget {
  final Widget sidebar;
  final Widget body;
  final Widget? detailPanel;
  final PreferredSizeWidget? appBar;

  const AdaptiveScaffold({
    super.key,
    required this.sidebar,
    required this.body,
    this.detailPanel,
    this.appBar,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.of(context).size.width;
    final selectedTaskId = ref.watch(selectedTaskIdProvider);

    if (width >= 900) {
      // 三栏布局：侧边栏 | 列表 | 详情面板
      return Scaffold(
        appBar: appBar,
        body: Row(
          children: [
            SizedBox(width: 280, child: sidebar),
            const VerticalDivider(width: 1),
            Expanded(child: body),
            if (selectedTaskId != null) ...[
              const VerticalDivider(width: 1),
              SizedBox(width: 360, child: detailPanel),
            ],
          ],
        ),
      );
    }

    if (width >= 600) {
      // 两栏布局：侧边栏 | 列表，详情面板覆盖在列表右侧滑入
      return Scaffold(
        appBar: appBar,
        body: Row(
          children: [
            SizedBox(width: 280, child: sidebar),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }

    // 窄屏：Drawer + 路由导航
    return Scaffold(
      appBar: appBar,
      drawer: Drawer(child: sidebar),
      body: body,
    );
  }
}
