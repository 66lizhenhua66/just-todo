import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_todo/core/theme/theme_colors.dart';
import 'package:just_todo/core/theme/theme_provider.dart';

class ThemePicker extends ConsumerWidget {
  const ThemePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentColor = ref.watch(themeColorProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: ThemeColors.presets.map((color) {
          final isSelected = currentColor.value == color.value;
          return GestureDetector(
            onTap: () => ref.read(themeColorProvider.notifier).state = color,
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
                boxShadow: isSelected
                  ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 6)]
                  : null,
              ),
              child: isSelected
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : null,
            ),
          );
        }).toList(),
      ),
    );
  }
}
