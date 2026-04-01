import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppThemeMode { light, dark, system }

final themeModeProvider = StateProvider<AppThemeMode>((ref) => AppThemeMode.system);
final themeColorProvider = StateProvider<Color>((ref) => const Color(0xFF4A7BF7));
