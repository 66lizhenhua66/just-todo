import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/services/notification_service.dart';

final _logFile = File('${Directory.current.path}/debug_log.txt');

void _log(String msg) {
  final line = '${DateTime.now()}: $msg\n';
  _logFile.writeAsStringSync(line, mode: FileMode.append);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _logFile.writeAsStringSync('=== Just Todo started ===\n');
  FlutterError.onError = (details) {
    _log('FlutterError: ${details.exceptionAsString()}');
    _log('Stack: ${details.stack}');
    FlutterError.presentError(details);
  };
  try {
    await NotificationService.init();
    _log('NotificationService init OK');
  } catch (e, st) {
    _log('NotificationService init FAILED: $e\n$st');
  }
  runApp(const ProviderScope(child: JustTodoApp()));
  _log('runApp called');
}
