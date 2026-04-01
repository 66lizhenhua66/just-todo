import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_todo/domain/entities/task_list.dart';
import 'package:just_todo/domain/providers/task_list_provider.dart';
import 'list_drawer_item.dart';
import 'list_edit_dialog.dart';

class ListDrawer extends ConsumerWidget {
  final String? selectedListId;
  final ValueChanged<String> onListSelected;

  const ListDrawer({
    super.key,
    this.selectedListId,
    required this.onListSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listsAsync = ref.watch(taskListsProvider);
    final currentPath = GoRouterState.of(context).uri.path;

    return listsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (lists) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Just Todo', style: Theme.of(context).textTheme.titleLarge),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.wb_sunny_outlined),
            title: const Text('我的一天'),
            selected: currentPath == '/today',
            onTap: () => context.go('/today'),
          ),
          ListTile(
            leading: const Icon(Icons.star_outline),
            title: const Text('重要'),
            selected: currentPath == '/important',
            onTap: () => context.go('/important'),
          ),
          ListTile(
            leading: const Icon(Icons.check_circle_outline),
            title: const Text('已完成'),
            selected: currentPath == '/completed',
            onTap: () => context.go('/completed'),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text('我的清单', style: Theme.of(context).textTheme.titleSmall),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => _showCreateDialog(context, ref),
                ),
              ],
            ),
          ),
          Expanded(
            child: ReorderableListView.builder(
              buildDefaultDragHandles: false,
              itemCount: lists.length,
              onReorder: (oldIndex, newIndex) {
                // 后续实现排序
              },
              itemBuilder: (context, index) {
                final list = lists[index];
                return ListDrawerItem(
                  key: ValueKey(list.id),
                  list: list,
                  isSelected: list.id == selectedListId,
                  onTap: () => onListSelected(list.id),
                  onEdit: () => _showEditDialog(context, ref, list),
                  onDelete: () => _confirmDelete(context, ref, list),
                );
              },
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('设置'),
            selected: currentPath == '/settings',
            onTap: () => context.go('/settings'),
          ),
        ],
      ),
    );
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => ListEditDialog(
        onSave: (name, color) async {
          await ref.read(taskListRepositoryProvider).createList(name, themeColor: color);
        },
      ),
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref, TaskList list) {
    showDialog(
      context: context,
      builder: (_) => ListEditDialog(
        initialName: list.name,
        initialColor: list.themeColor,
        onSave: (name, color) async {
          await ref.read(taskListRepositoryProvider).updateList(
            list.copyWith(name: name, themeColor: color));
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, TaskList list) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('删除清单'),
        content: Text('确定要删除「${list.name}」及其所有任务吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          TextButton(
            onPressed: () {
              ref.read(taskListRepositoryProvider).deleteList(list.id);
              Navigator.pop(context);
            },
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}
