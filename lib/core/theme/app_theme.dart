import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData light({Color seedColor = const Color(0xFF4A7BF7)}) =>
    ThemeData(
      colorSchemeSeed: seedColor,
      useMaterial3: true,
      brightness: Brightness.light,
      appBarTheme: const AppBarTheme(centerTitle: false),
    );

  static ThemeData dark({Color seedColor = const Color(0xFF4A7BF7)}) =>
    ThemeData(
      colorSchemeSeed: seedColor,
      useMaterial3: true,
      brightness: Brightness.dark,
      appBarTheme: const AppBarTheme(centerTitle: false),
    );
}
