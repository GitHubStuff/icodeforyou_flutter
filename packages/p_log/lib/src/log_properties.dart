// packages/p_log/lib/src/log_properties.dart

import 'package:p_log/src/terminal_colors.dart' show TerminalColor;

///
enum LogProperties {
  /// Detailed diagnostics and debugging information.
  ///
  /// Represented by the 🐞 emoji and [LogColor.white].
  debug('🐞', .brightCyan),

  /// Standard runtime debug prints and routine tracing output.
  ///
  /// Represented by the 🖨️ emoji and muted [LogColor.grey].
  debugPrint('🖨️', .grey),

  /// Critical failures, unhandled exceptions, and fatal errors.
  ///
  /// Represented by the 💥 emoji and prominent [LogColor.red].
  error('💥', .red),

  /// Code tracing
  ///
  /// Represent by:
  trace('📍', .magenta),

  /// Recoverable issues, unexpected states, or deprecation warnings.
  ///
  /// Represented by the ⚠️ emoji and cautionary [LogColor.yellow].
  warning('⚠️', .yellow),
  ;

  /// Creates a log category with a dedicated [emoji] indicator and
  /// terminal [color].
  const LogProperties(this.emoji, this.color);

  /// Visual indicator prefix representing the log level.
  final String emoji;

  /// terminal text color for debugPrint()
  final TerminalColor color;
}
