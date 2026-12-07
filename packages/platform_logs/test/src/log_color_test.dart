// packages/platform_logs/test/src/log_color_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:platform_logs/src/log_color.dart';

void main() {
  /// Every [LogColor] paired with the SGR escape sequence it must carry,
  /// in declaration order.
  const expectedCodes = <LogColor, String>{
    LogColor.black: '\x1B[30m',
    LogColor.red: '\x1B[31m',
    LogColor.green: '\x1B[32m',
    LogColor.yellow: '\x1B[33m',
    LogColor.blue: '\x1B[34m',
    LogColor.magenta: '\x1B[35m',
    LogColor.cyan: '\x1B[36m',
    LogColor.white: '\x1B[37m',
    LogColor.grey: '\x1B[90m',
    LogColor.brightRed: '\x1B[91m',
    LogColor.brightGreen: '\x1B[92m',
    LogColor.brightYellow: '\x1B[93m',
    LogColor.brightBlue: '\x1B[94m',
    LogColor.brightMagenta: '\x1B[95m',
    LogColor.brightCyan: '\x1B[96m',
    LogColor.brightWhite: '\x1B[97m',
  };

  group('LogColor', () {
    group('values', () {
      test('declares exactly the expected colors in SGR order', () {
        expect(LogColor.values, orderedEquals(expectedCodes.keys));
      });

      test('gives every color a unique escape code', () {
        final codes = LogColor.values.map((color) => color.code).toSet();

        expect(codes, hasLength(LogColor.values.length));
      });
    });

    group('reset', () {
      test('is the SGR 0 escape sequence', () {
        expect(LogColor.reset, '\x1B[0m');
      });

      test('differs from every color code', () {
        for (final color in LogColor.values) {
          expect(color.code, isNot(LogColor.reset), reason: color.name);
        }
      });
    });

    group('code', () {
      for (final entry in expectedCodes.entries) {
        test('${entry.key.name} carries its SGR escape sequence', () {
          expect(entry.key.code, entry.value);
        });
      }
    });

    group('wrap', () {
      for (final entry in expectedCodes.entries) {
        test('${entry.key.name} prefixes its code and appends reset', () {
          expect(
            entry.key.wrap('message'),
            '${entry.value}message\x1B[0m',
          );
        });
      }

      test('returns only code and reset for empty text', () {
        expect(LogColor.green.wrap(''), '\x1B[32m\x1B[0m');
      });

      test('preserves the wrapped text verbatim', () {
        const text = '  multi\nline 🐞 text  ';

        final wrapped = LogColor.cyan.wrap(text);

        expect(wrapped, startsWith(LogColor.cyan.code));
        expect(wrapped, endsWith(LogColor.reset));
        expect(
          wrapped.substring(
            LogColor.cyan.code.length,
            wrapped.length - LogColor.reset.length,
          ),
          text,
        );
      });

      test('does not strip escape codes already inside the text', () {
        final inner = LogColor.red.wrap('inner');

        expect(
          LogColor.blue.wrap(inner),
          '\x1B[34m\x1B[31minner\x1B[0m\x1B[0m',
        );
      });
    });
  });
}
