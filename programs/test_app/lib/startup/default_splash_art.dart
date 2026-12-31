// programs/test_app/lib/startup/default_splash_art.dart

import 'package:material_ui/material_ui.dart';

/// The first screen the user sees. Replace the logo with your own.
class DefaultSplashArt extends StatelessWidget {
  /// Creates the splash screen.
  const DefaultSplashArt({super.key});

  /// Navigation rouute
  static String get route => '/default_splash_art';

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: FlutterLogo(size: 120)));
  }
}
