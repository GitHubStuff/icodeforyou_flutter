// programs/p_log_demo/lib/main.dart

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:p_log/p_log.dart' show PLog;
import 'package:status_bar_visibility/status_bar_visibility.dart';

final _statusBar = StatusBarVisibility();

Future<void> main() async {
  // Required before any plugin call that happens before runApp.
  WidgetsFlutterBinding.ensureInitialized();

  await _statusBar.initialize(isHidden: true);

  PLog.demo();

  runApp(const MainApp());
}

/// Root widget of the app.
///
/// Shows the status bar once, a short delay after launch, on platforms
/// that support it.
class MainApp extends StatefulWidget {
  /// Creates the root widget.
  const new({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  static const _showStatusBarDelay = Duration(seconds: 3);

  Timer? _statusBarTimer;

  @override
  void initState() {
    super.initState();
    _statusBarTimer = Timer(_showStatusBarDelay, _showStatusBar);
  }

  @override
  void dispose() {
    _statusBarTimer?.cancel();
    super.dispose();
  }

  void _showStatusBar() {
    // Stays uninitialized on platforms without a controllable status bar,
    // where changing the visibility would throw.
    if (!_statusBar.isInitialized()) return;

    unawaited(_statusBar.setStatusBarVisibility(isHidden: false));
  }

  @override
  Widget build(BuildContext context) {
    PLog.d('Debug');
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
