// programs/p_log_tester/lib/main.dart

import 'package:flutter/material.dart';
import 'package:p_log/p_log.dart' show PLog;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  PLog.demo();
  PLog.demoColor();
  PLog.demoProperties();
  runApp(const MainApp());
}

/// Run point of the app
class MainApp extends StatelessWidget {
  /// Simple stateless widget
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text('Hello World!', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}
