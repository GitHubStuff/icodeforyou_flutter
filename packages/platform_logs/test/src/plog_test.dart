// packages/platform_logs/test/src/plog_test.dart

import 'package:ext_datetime/ext_datetime.dart' show ExtDateTime;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_logs/platform_logs.dart';
import 'package:platform_logs/src/log_color.dart';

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

  /// Length of an `HH:mm:ss` timestamp.
  const stampLength = 8;

  /// Everything handed to [debugPrint] during the current test.
  late List<String?> printed;
  late DebugPrintCallback originalDebugPrint;

  setUp(() {
    printed = <String?>[];
    originalDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) => printed.add(message);
  });

  tearDown(() {
    debugPrint = originalDebugPrint;
  });

  /// Runs [log] and verifies the parts of its result every level shares:
  /// the text is wrapped in [color] and reset, and it opens with an
  /// `HH:mm:ss` timestamp taken while [log] ran.
  ///
  /// Returns what follows the timestamp — the tag, emoji and message — with
  /// the color codes removed, for the caller to pin exactly.
  String afterStamp(String Function() log, LogColor color) {
    // The clock is not injectable, so bracket the call: the stamp must match
    // the second before or the second after, whichever the call landed in.
    final before = DateTime.now().timeStamp();
    final result = log();
    final after = DateTime.now().timeStamp();

    expect(result, startsWith(color.code));
    expect(result, endsWith(LogColor.reset));

    final body = result.substring(
      color.code.length,
      result.length - LogColor.reset.length,
    );
    expect(body.length, greaterThanOrEqualTo(stampLength));

    final stamp = body.substring(0, stampLength);
    expect(stamp, matches(RegExp(r'^\d{2}:\d{2}:\d{2}$')));
    expect(stamp, anyOf(before, after));

    return body.substring(stampLength);
  }

  group('PLog', () {
    group('d', () {
      test('logs with the DBUG tag, lady beetle and white by default', () {
        expect(
          afterStamp(() => PLog.d('hello'), LogColor.white),
          ' DBUG $ladyBeetle: hello',
        );
      });

      test('honours a custom tag', () {
        expect(
          afterStamp(() => PLog.d('hello', tag: 'AUTH'), LogColor.white),
          ' AUTH $ladyBeetle: hello',
        );
      });

      test('hands the returned text to debugPrint exactly once', () {
        final result = PLog.d('hello');

        expect(printed, [result]);
      });
    });

    group('dp', () {
      test('logs with a blank tag, printer and grey', () {
        // The empty tag is padded to four spaces, between the two separators.
        expect(
          afterStamp(() => PLog.dp('hello'), LogColor.grey),
          '      $printer: hello',
        );
      });

      test('hands the returned text to debugPrint exactly once', () {
        final result = PLog.dp('hello');

        expect(printed, [result]);
      });
    });

    group('e', () {
      test('logs with the padded ERR tag, collision and red by default', () {
        expect(
          afterStamp(() => PLog.e('failed'), LogColor.red),
          ' ERR  $collision: failed',
        );
      });

      test('honours a custom tag', () {
        expect(
          afterStamp(() => PLog.e('failed', tag: 'HTTP'), LogColor.red),
          ' HTTP $collision: failed',
        );
      });

      test('hands the returned text to debugPrint exactly once', () {
        final result = PLog.e('failed');

        expect(printed, [result]);
      });
    });

    group('w', () {
      test('logs with the WARN tag, warning sign and yellow by default', () {
        expect(
          afterStamp(() => PLog.w('careful'), LogColor.yellow),
          ' WARN $warningSign: careful',
        );
      });

      test('honours a custom tag', () {
        expect(
          afterStamp(() => PLog.w('careful', tag: 'DISK'), LogColor.yellow),
          ' DISK $warningSign: careful',
        );
      });

      test('hands the returned text to debugPrint exactly once', () {
        final result = PLog.w('careful');

        expect(printed, [result]);
      });
    });

    group('tag abbreviation', () {
      test('keeps a four-character tag as is', () {
        expect(
          afterStamp(() => PLog.d('x', tag: 'ABCD'), LogColor.white),
          ' ABCD $ladyBeetle: x',
        );
      });

      test('cuts a longer tag down to its first four characters', () {
        expect(
          afterStamp(() => PLog.d('x', tag: 'NETWORK'), LogColor.white),
          ' NETW $ladyBeetle: x',
        );
        expect(
          afterStamp(() => PLog.e('x', tag: 'ABCDE'), LogColor.red),
          ' ABCD $collision: x',
        );
      });

      test('right-pads a shorter tag to four characters', () {
        expect(
          afterStamp(() => PLog.d('x', tag: 'ABC'), LogColor.white),
          ' ABC  $ladyBeetle: x',
        );
        expect(
          afterStamp(() => PLog.w('x', tag: 'A'), LogColor.yellow),
          ' A    $warningSign: x',
        );
      });

      test('renders an empty tag as four spaces', () {
        expect(
          afterStamp(() => PLog.d('x', tag: ''), LogColor.white),
          '      $ladyBeetle: x',
        );
      });
    });

    group('message', () {
      test('an empty message leaves only the prefix', () {
        expect(
          afterStamp(() => PLog.d(''), LogColor.white),
          ' DBUG $ladyBeetle: ',
        );
      });

      test('is kept verbatim, including newlines and separators', () {
        const message = '  first: line\nsecond line  ';

        expect(
          afterStamp(() => PLog.e(message), LogColor.red),
          ' ERR  $collision: $message',
        );
      });

      test('each call prints its own line, in order', () {
        final first = PLog.d('one');
        final second = PLog.dp('two');
        final third = PLog.e('three');
        final fourth = PLog.w('four');

        expect(printed, [first, second, third, fourth]);
      });
    });
  });
}
