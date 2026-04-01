import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/domain/providers/task_provider.dart';

class CompletedPage extends ConsumerWidget {
  const CompletedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 获取所有已完成任务
    return Scaffold(
      appBar: AppBar(title: const Text('已完成')),
      body: const Center(child: Text('已完成任务列表')),
    );
  }
}
