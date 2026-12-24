// packages/p_log/test/src/terminal_colors_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:p_log/src/terminal_colors.dart' show TerminalColor;

const Map<TerminalColor, String> _codes = {
  TerminalColor.black: '\x1B[30m',
  TerminalColor.red: '\x1B[31m',
  TerminalColor.green: '\x1B[32m',
  TerminalColor.yellow: '\x1B[33m',
  TerminalColor.blue: '\x1B[34m',
  TerminalColor.magenta: '\x1B[35m',
  TerminalColor.cyan: '\x1B[36m',
  TerminalColor.white: '\x1B[37m',
  TerminalColor.grey: '\x1B[90m',
  TerminalColor.brightRed: '\x1B[91m',
  TerminalColor.brightGreen: '\x1B[92m',
  TerminalColor.brightYellow: '\x1B[93m',
  TerminalColor.brightBlue: '\x1B[94m',
  TerminalColor.brightMagenta: '\x1B[95m',
  TerminalColor.brightCyan: '\x1B[96m',
  TerminalColor.brightWhite: '\x1B[97m',
};

void main() {
  group('TerminalColor', () {
    test('the expected codes cover every color', () {
      expect(_codes.keys, unorderedEquals(TerminalColor.values));
    });

    test('reset clears all attributes', () {
      expect(TerminalColor.reset, '\x1B[0m');
    });

    for (final MapEntry(key: color, value: code) in _codes.entries) {
      test('${color.name} wraps text in its code and the reset', () {
        expect(color.code, code);
        expect(color.wrap('text'), '${code}text\x1B[0m');
      });
    }
  });
}
