// programs/{{name.snakeCase()}}/lib/startup/stopped_screen.dart

import 'package:material_ui/material_ui.dart';

/// Shown when start-up stops for good, with the reason in [message].
class StoppedScreen extends StatelessWidget {
  /// Creates a stopped screen that shows [message].
  const StoppedScreen({required this.message, super.key});

  /// Tells the user why the app did not start.
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
