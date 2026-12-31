// programs/test_app/lib/destinations/home_screen/home_screen.dart

import 'package:material_ui/material_ui.dart';
import 'package:test_app/navigation/menu_bar_screen.dart' show MenuBarScreen;

/// The app's home screen, shown once the launch splash has finished.
///
/// Leaves the status bar alone: the splash route restores it before
/// navigating away.
class HomeScreen extends StatelessWidget {
  /// Creates the home screen.
  const new({super.key});

  /// Route of this screen.
  static const String route = '/home';

  @override
  Widget build(BuildContext context) => const MenuBarScreen();
}
