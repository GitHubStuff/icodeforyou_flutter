// packages/platform_logs/test/src/log_message_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:platform_logs/src/log_color.dart';
import 'package:platform_logs/src/log_message.dart';

void main() {
  // Emoji are written as code-point escapes so the invisible U+FE0F
  // variation selector carried by two of them is explicit in the test.

  /// 🐞 LADY BEETLE.
  const ladyBeetle = '\u{1F41E}';

  /// 🖨️ PRINTER followed by VARIATION SELECTOR-16.
  const printer = '\u{1F5A8}\u{FE0F}';

  /// 💥 COLLISION SYMBOL.
  const collision = '\u{1F4A5}';

  /// ⚠️ WARNING SIGN followed by VARIATION SELECTOR-16.
  const warningSign = '\u{26A0}\u{FE0F}';

  /// Every [LogMessage] paired with the emoji and color it must carry, in
  /// declaration order.
  const expected = <LogMessage, (String, LogColor)>{
    LogMessage.debug: (ladyBeetle, LogColor.white),
    LogMessage.debugPrint: (printer, LogColor.grey),
    LogMessage.error: (collision, LogColor.red),
    LogMessage.warning: (warningSign, LogColor.yellow),
  };

  group('LogMessage', () {
    group('values', () {
      test('declares exactly the expected levels in order', () {
        expect(LogMessage.values, orderedEquals(expected.keys));
      });

      test('gives every level a unique emoji', () {
        final emojis = LogMessage.values.map((level) => level.emoji).toSet();

        expect(emojis, hasLength(LogMessage.values.length));
      });

      test('gives every level a unique color', () {
        final colors = LogMessage.values.map((level) => level.color).toSet();

        expect(colors, hasLength(LogMessage.values.length));
      });
    });

    group('emoji', () {
      for (final MapEntry(key: level, value: (emoji, _)) in expected.entries) {
        test('${level.name} carries its emoji', () {
          expect(level.emoji, emoji);
        });
      }

      test('is never empty', () {
        for (final level in LogMessage.values) {
          expect(level.emoji, isNotEmpty, reason: level.name);
        }
      });
    });

    group('color', () {
      for (final MapEntry(key: level, value: (_, color)) in expected.entries) {
        test('${level.name} carries its color', () {
          expect(level.color, color);
        });
      }

      test('is set for every level', () {
        for (final level in LogMessage.values) {
          expect(level.color, isNotNull, reason: level.name);
        }
      });
    });

    group('emoji and color together', () {
      for (final MapEntry(key: level, value: (emoji, color))
          in expected.entries) {
        test('${level.name} wraps its emoji in its color', () {
          expect(
            level.color?.wrap(level.emoji),
            '${color.code}$emoji${LogColor.reset}',
          );
        });
      }
    });
  });
}
