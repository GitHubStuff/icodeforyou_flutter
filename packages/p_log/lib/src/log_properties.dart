// packages/p_log/lib/src/log_properties.dart

import 'package:p_log/src/terminal_colors.dart' show TerminalColor;

/// The log categories, each with its emoji and terminal color.
enum LogProperties {
  /// Detailed diagnostics and debugging information.
  ///
  /// Represented by the 🐞 emoji and [TerminalColor.brightCyan].
  debug('🐞', .brightCyan),

  /// Standard runtime debug prints and routine tracing output.
  ///
  /// Represented by the 🖨️ emoji and muted [TerminalColor.grey].
  debugPrint('🖨️', .grey),

  /// Critical failures, unhandled exceptions, and fatal errors.
  ///
  /// Represented by the 💥 emoji and prominent [TerminalColor.red].
  error('💥', .red),

  /// Code tracing.
  ///
  /// Represented by the 📍 emoji and [TerminalColor.magenta].
  trace('📍', .magenta),

  /// Recoverable issues, unexpected states, or deprecation warnings.
  ///
  /// Represented by the ⚠️ emoji and cautionary
  /// [TerminalColor.yellow].
  warning('⚠️', .yellow);

  /// Creates a log category with a dedicated [emoji] indicator and
  /// terminal [color].
  new(this.emoji, this.color);

  /// Visual indicator prefix representing the log level.
  final String emoji;

  /// Terminal text color of the log line.
  final TerminalColor color;
}
