import 'package:flutter/material.dart';

class JustTodoApp extends StatelessWidget {
  const JustTodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Just Todo',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF4A7BF7),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(child: Text('Just Todo')),
      ),
    );
  }
}
