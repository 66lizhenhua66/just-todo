import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_todo/features/important/important_page.dart';
import 'package:just_todo/features/tasks/task_list_page.dart';
import 'package:just_todo/features/tasks/task_detail_page.dart';
import 'package:just_todo/features/tasks/task_detail_panel.dart';
import 'package:just_todo/features/schedule/schedule_page.dart';
import 'package:just_todo/features/search/search_page.dart';
import 'package:just_todo/features/completed/completed_page.dart';
import 'package:just_todo/features/settings/settings_page.dart';
import 'package:just_todo/shared/widgets/adaptive_scaffold.dart';
import 'package:just_todo/features/lists/list_drawer.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/today',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        final listId = state.uri.pathSegments.length > 1 ? state.uri.pathSegments[1] : null;
        return AdaptiveScaffold(
          sidebar: ListDrawer(
            selectedListId: listId,
            onListSelected: (id) => context.go('/list/$id'),
          ),
          body: child,
          detailPanel: const TaskDetailPanel(),
        );
      },
      routes: [
        GoRoute(
          path: '/today',
          builder: (_, __) => const SchedulePage(),
        ),
        GoRoute(
          path: '/important',
          builder: (_, __) => const ImportantPage(),
        ),
        GoRoute(
          path: '/list/:id',
          builder: (_, state) => TaskListPage(listId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/task/:id',
          builder: (_, state) => TaskDetailPage(taskId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/search',
          builder: (_, __) => const SearchPage(),
        ),
        GoRoute(
          path: '/completed',
          builder: (_, __) => const CompletedPage(),
        ),
        GoRoute(
          path: '/settings',
          builder: (_, __) => const SettingsPage(),
        ),
      ],
    ),
  ],
);
