// programs/{{name.snakeCase()}}/lib/main.dart

import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:status_bar_android/status_bar_android.dart'
    as status_bar_android;
import 'package:status_bar_ios/status_bar_ios.dart' as status_bar_ios;

void main() {
  // Required before any plugin call that happens before runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // The native launch setup has already hidden the status bar. Not awaited, so
  // a plugin failure is reported without stopping the app from starting.
  unawaited(_hideStatusBar());
  runApp(const MainApp());
}

/// Hands the hidden status bar to the plugin for the running platform.
///
/// The plugins do not check the platform, so the check is made here.
Future<void> _hideStatusBar() async {
  if (kIsWeb) {
    return;
  }
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      await status_bar_android.StatusBar.setVisibility(isHidden: true);
    case TargetPlatform.iOS:
      await status_bar_ios.StatusBar.setVisibility(isHidden: true);
    case TargetPlatform.fuchsia:
    case TargetPlatform.linux:
    case TargetPlatform.macOS:
    case TargetPlatform.windows:
      return;
  }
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
