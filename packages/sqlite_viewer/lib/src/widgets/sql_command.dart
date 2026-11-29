// packages/sqlite_viewer/lib/src/widgets/sql_command.dart

import 'package:flutter/material.dart';

/// The text style of the button's label.
const TextStyle _style = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.bold,
);

/// {@template sql_command}
/// A button that is the entry point for entering SQL commands against the
/// database being viewed.
///
/// Renders an [ElevatedButton] labelled `'Enter SQL commands'`.
///
/// The button is enabled, but pressing it currently does nothing: the
/// popover editor it is meant to open has not been rebuilt yet.
/// {@endtemplate}
class SqlCommand extends StatelessWidget {
  /// {@macro sql_command}
  const SqlCommand({super.key});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        // TODO(steven): Recreate some kind of popover handle
      },
      child: _child(),
    );
  }

  /// Builds the button's label.
  Widget _child() {
    return const Text(
      'Enter SQL commands',
      style: _style,
    );
  }
}
