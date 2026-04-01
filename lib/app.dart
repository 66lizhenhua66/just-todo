import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:just_todo/core/theme/app_theme.dart';
import 'package:just_todo/core/theme/theme_provider.dart';
import 'package:just_todo/core/router/app_router.dart';

class JustTodoApp extends ConsumerWidget {
  const JustTodoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final color = ref.watch(themeColorProvider);

    final themeMode = switch (mode) {
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
      AppThemeMode.system => ThemeMode.system,
    };

    return MaterialApp.router(
      title: 'Just Todo',
      theme: AppTheme.light(seedColor: color),
      darkTheme: AppTheme.dark(seedColor: color),
      themeMode: themeMode,
      routerConfig: appRouter,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
