// programs/{{name.snakeCase()}}/lib/startup/spinner_screen.dart

import 'package:material_ui/material_ui.dart';

/// Shown when the tasks need longer than the splash.
class SpinnerScreen extends StatelessWidget {
  /// Creates the spinner screen.
  const SpinnerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(semanticsLabel: 'Starting the app'),
      ),
    );
  }
}
