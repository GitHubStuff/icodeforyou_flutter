// packages/analog_clock_widget/test/clock_painter_test.dart

// clock_painter_test.dart
// ignore_for_file: lines_longer_than_80_chars, use_setters_to_change_properties

import 'package:analog_clock_widget/analog_clock_widget.dart'
    show AnalogClock, ClockFaceStyle, ClockStyle, HandStyle, TimeProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Fixed time provider to deterministically tick the clock in tests.
class _FixedTime implements TimeProvider {
  _FixedTime(this._now);
  DateTime _now;
  @override
  DateTime get now => _now;
  void setNow(DateTime t) => _now = t;
}

Widget _host(Widget child) {
  return MaterialApp(
    theme: ThemeData.from(colorScheme: const ColorScheme.light()),
    home: Scaffold(body: Center(child: child)),
  );
}

/// Ticks on a classic face: one per minute.
const int _classicTickCount = 60;

/// Hands on the default style: hour, minute and second, each one line.
const int _defaultHandCount = 3;

/// Draw order after the ticks is hour hand, then minute hand.
const int _minuteHandLineIndex = _classicTickCount + 1;

/// The clock's own canvas, as opposed to any other [CustomPaint] in the app.
Finder get _clockCanvas => find.descendant(
  of: find.byType(AnalogClock),
  matching: find.byType(CustomPaint),
);

/// Pumps a default-radius, default-style clock frozen at [utcTime].
///
/// The key forces a fresh state per time, so the painter always holds
/// exactly [utcTime] without waiting on the one-second tick stream.
Future<void> _pumpDefaultClock(WidgetTester tester, DateTime utcTime) {
  return tester.pumpWidget(
    _host(
      AnalogClock(
        key: ValueKey<DateTime>(utcTime),
        timeProvider: _FixedTime(utcTime),
        utcMinuteOffset: 0,
      ),
    ),
  );
}

/// Records the start and end points of every line the clock painter draws.
List<(Offset, Offset)> _paintedLines() {
  final lines = <(Offset, Offset)>[];
  expect(
    _clockCanvas,
    paints..everything((Symbol method, List<dynamic> arguments) {
      if (method == #drawLine) {
        lines.add((arguments[0] as Offset, arguments[1] as Offset));
      }
      return true;
    }),
  );
  return lines;
}

/// Records the end point of every line the clock painter draws, in order.
List<Offset> _paintedLineEnds() =>
    _paintedLines().map((line) => line.$2).toList();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AnalogClock → painter behavior via widget', () {
    testWidgets('classic face + traditional hands + seconds + numbers', (
      tester,
    ) async {
      final time = _FixedTime(DateTime(2024, 1, 15, 3, 27, 42));

      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 220,
            height: 220,
            child: AnalogClock(
              radius: 100,
              timeProvider: time,
            ),
          ),
        ),
      );
      await tester.pump(); // first paint

      // Change time to trigger shouldRepaint(dateTime)
      time.setNow(DateTime(2024, 1, 15, 4, 10, 5));
      await tester.pump(const Duration(milliseconds: 16)); // repaint

      expect(find.byType(AnalogClock), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets(
      'modern face + modern hands (thicker) + no seconds + numbers off/on',
      (tester) async {
        final time = _FixedTime(DateTime(2024, 1, 15, 10, 5, 30));

        // Initial: numbers ON, seconds OFF (exercises config variants)
        await tester.pumpWidget(
          _host(
            SizedBox(
              width: 210,
              height: 210,
              child: AnalogClock(
                radius: 96,
                style: const ClockStyle(
                  faceStyle:
                      ClockFaceStyle.modern, // exercises _drawModernTicks
                  handStyle: HandStyle.modern, // exercises _drawModernHand
                  showSecondHand: false, // skip second hand
                ),
                timeProvider: time,
              ),
            ),
          ),
        );
        await tester.pump();

        // Flip config to trigger shouldRepaint(configuration) and second hand path
        await tester.pumpWidget(
          _host(
            SizedBox(
              width: 210,
              height: 210,
              child: AnalogClock(
                radius: 96,
                style: const ClockStyle(
                  faceStyle: ClockFaceStyle.modern,
                  handStyle: HandStyle.modern,
                  showNumbers: false, // numbers disabled
                ),
                timeProvider: time,
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 16));

        expect(find.byType(AnalogClock), findsOneWidget);
      },
    );

    testWidgets(
      'minimal face (dots) + sleek hands, scaled down by a FittedBox',
      (tester) async {
        final time = _FixedTime(DateTime(2024, 1, 15, 12));

        // FittedBox scales the clock down on screen; the painter still
        // lays out at the full radius.
        await tester.pumpWidget(
          _host(
            SizedBox(
              width: 34,
              height: 34,
              child: FittedBox(
                child: AnalogClock(
                  radius: 60,
                  style: const ClockStyle(
                    faceStyle: ClockFaceStyle.minimal, // exercises _drawMinimalTicks dots; numbers ignored
                    handStyle: HandStyle.sleek, // exercises _drawSleekHand
                  ),
                  timeProvider: time,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        // Nudge time to verify repaint still succeeds when scaled down
        time.setNow(DateTime(2024, 1, 15, 12, 30, 45));
        await tester.pump(const Duration(milliseconds: 16));

        expect(find.byType(AnalogClock), findsOneWidget);
      },
    );

    test('constructor enforces minimum radius', () {
      // Must throw when radius is below the widget minimum
      expect(() => AnalogClock(radius: 1), throwsArgumentError);
    });
  });

  // Regression: the painter used to compare its inset canvas radius against
  // the widget-level minimum, so clocks near the minimum lost their ticks
  // and their minute sweep.
  group('AnalogClock → painter at the default radius', () {
    testWidgets('draws every tick mark', (tester) async {
      await _pumpDefaultClock(tester, DateTime.utc(2024, 1, 15, 3, 27, 42));

      expect(
        _clockCanvas,
        paintsExactlyCountTimes(
          #drawLine,
          _classicTickCount + _defaultHandCount,
        ),
      );
    });

    testWidgets('sweeps the minute hand as the seconds advance', (
      tester,
    ) async {
      await _pumpDefaultClock(tester, DateTime.utc(2024, 1, 15, 12));
      final atZeroSeconds = _paintedLineEnds()[_minuteHandLineIndex];

      await _pumpDefaultClock(tester, DateTime.utc(2024, 1, 15, 12, 0, 30));
      final atThirtySeconds = _paintedLineEnds()[_minuteHandLineIndex];

      // Same minute, different second: the hand only moves if it sweeps.
      expect(atThirtySeconds, isNot(atZeroSeconds));
    });

    testWidgets('aligns the minute hand on the exact mark at :00 seconds', (
      tester,
    ) async {
      await _pumpDefaultClock(tester, DateTime.utc(2024, 1, 15, 12));
      final (centerTop, topEnd) = _paintedLines()[_minuteHandLineIndex];

      expect(topEnd.dx, closeTo(centerTop.dx, 1e-6));
      expect(topEnd.dy, lessThan(centerTop.dy));

      await _pumpDefaultClock(tester, DateTime.utc(2024, 1, 15, 12, 15));
      final (centerRight, rightEnd) = _paintedLines()[_minuteHandLineIndex];

      expect(rightEnd.dx, greaterThan(centerRight.dx));
      expect(rightEnd.dy, closeTo(centerRight.dy, 1e-6));
    });
  });
}
