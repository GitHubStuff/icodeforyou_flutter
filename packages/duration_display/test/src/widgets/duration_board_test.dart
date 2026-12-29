// packages/duration_display/test/src/widgets/duration_board_test.dart

import 'package:duration_display/duration_display.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_look.dart';

void main() {
  const line = DurationBoardStyle.line;
  const underADay = CalendarDuration(minutes: 5, seconds: 7);

  testWidgets('tiles show captioned numbers and a clock', (tester) async {
    await pumpLook(tester, const DurationBoard(value: sample));
    expect(textsIn(tester), [
      ...['2', 'yr', '3', 'mo', '1', 'wk', '4', 'day'],
      ...['06', 'hr', ':', '30', 'min', ':', '15', 'sec'],
    ]);
  });

  testWidgets('line shows symbols and a clock', (tester) async {
    await pumpLook(tester, const DurationBoard(value: sample, style: line));
    expect(textsIn(tester), ['2y', '3mo', '1w', '4d', '06:30:15']);
  });

  testWidgets('keeps the whole clock under an hour', (tester) async {
    await pumpLook(tester, const DurationBoard(value: underADay, style: line));
    expect(textsIn(tester), ['00:05:07']);
  });

  testWidgets('shows a full clock for zero', (tester) async {
    await pumpLook(
      tester,
      const DurationBoard(value: CalendarDuration(), style: line),
    );
    expect(textsIn(tester), ['00:00:00']);
  });

  testWidgets('shows leading zeros when asked', (tester) async {
    await pumpLook(
      tester,
      const DurationBoard(
        value: underADay,
        style: line,
        format: DurationFormat(showLeadingZeros: true),
      ),
    );
    expect(textsIn(tester), ['0y', '0mo', '0w', '0d', '00:05:07']);
  });

  testWidgets('has no clock when the smallest unit is the day', (tester) async {
    const format = DurationFormat(smallestUnit: DurationUnit.day);
    await pumpLook(tester, const DurationBoard(value: sample, format: format));
    expect(textsIn(tester), ['2', 'yr', '3', 'mo', '1', 'wk', '4', 'day']);
    await pumpLook(
      tester,
      const DurationBoard(value: sample, style: line, format: format),
    );
    expect(textsIn(tester), ['2y', '3mo', '1w', '4d']);
  });

  testWidgets('follows compressAt', (tester) async {
    await pumpLook(
      tester,
      const DurationBoard(
        value: underADay,
        style: line,
        format: DurationFormat(compressAt: DurationUnit.hour),
      ),
    );
    expect(textsIn(tester), ['05:07']);
  });

  testWidgets('puts the minus sign on the first number', (tester) async {
    await pumpLook(
      tester,
      const DurationBoard(
        value: CalendarDuration(minutes: 5, isNegative: true),
        style: line,
      ),
    );
    expect(textsIn(tester), ['-00:05:00']);
  });

  testWidgets('shrinks when there is too little room', (tester) async {
    for (final style in DurationBoardStyle.values) {
      await pumpLook(
        tester,
        DurationBoard(value: sample, style: style),
        width: 120,
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(FittedBox)).width, 120);
    }
  });

  testWidgets('the clock reads left to right in a right-to-left app', (
    tester,
  ) async {
    await pumpLook(
      tester,
      const DurationBoard(value: sample),
      textDirection: TextDirection.rtl,
    );
    expect(
      tester.getCenter(find.text('06')).dx,
      lessThan(tester.getCenter(find.text('15')).dx),
    );
  });
}
