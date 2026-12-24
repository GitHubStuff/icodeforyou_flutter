// packages/p_log/lib/src/p_log.dart

import 'dart:developer' as developer;

import 'package:intl/intl.dart';
import 'package:p_log/src/log_properties.dart' show LogProperties;
import 'package:p_log/src/terminal_colors.dart' show TerminalColor;

///
final class PLog {
  // static String _color(String text, {required LogColor logColor}) =>
  //     logColor.wrap(text);

  static String _df() => DateFormat('DDD-HH:mm:ss').format(DateTime.now());

  static String _makeTag({required String of}) {
    const emptyTag = 'TAG';
    const tagLength = 3;

    if (of.isEmpty) return emptyTag;

    return of.padRight(tagLength).substring(0, tagLength);
  }

  ///
  static void _plog(
    LogProperties logMessage,
    String message,
    String tag,
  ) {
    final mark = _makeTag(of: tag);
    final emoji = logMessage.emoji;

    final rawString = '${_df()} [$mark] $emoji $message';
    final fmtString = logMessage.color.wrap(rawString);
    developer.log(fmtString);
  }

  ///
  ///
  static void demo() {
    developer.log('demo logging');
    d('Debug');
    e('Error');
    t('trace');
    developer.log('');
  }

  ///
  static void demoColor() {
    developer.log('demoColor');
    for (final TerminalColor tc in TerminalColor.values) {
      final color = tc.code;
      final name = tc.name;
      developer.log('$color $name${TerminalColor.reset}');
    }
    developer.log('');
  }

  ///
  static void demoProperties() {
    developer.log('demoProperties');
    for (final LogProperties properties in LogProperties.values) {
      final emoji = properties.emoji;
      final color = properties.color;
      final name = color.name;
      final code = color.code;
      developer.log('$code$emoji $name${TerminalColor.reset}');
    }
    developer.log('');
  }

  ///
  static void d(String message, {String tag = 'DBG'}) =>
      _plog(.debug, message, tag);

  ///
  static void e(String message, {String tag = 'ERR'}) =>
      _plog(.error, message, tag);

  ///
  static void t(String message, {String tag = 'TRC'}) =>
      _plog(.trace, message, tag);
}
