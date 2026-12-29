// packages/duration_display/test/src/widgets/duration_full_test.dart

import 'package:duration_display/duration_display.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_look.dart';

void main() {
  const days = DurationFormat(smallestUnit: DurationUnit.day);

  for (final axis in Axis.values) {
    testWidgets('$axis centers each number above its caption', (tester) async {
      await pumpLook(
        tester,
        DurationFull(value: sample, axis: axis, format: days),
      );
      expect(textsIn(tester), [
        ...['2', 'years', '3', 'months', '1', 'week', '4', 'days'],
      ]);

      final number = tester.getRect(find.text('3'));
      final caption = tester.getRect(find.text('months'));
      expect(number.center.dx, moreOrLessEquals(caption.center.dx));
      expect(number.bottom, lessThanOrEqualTo(caption.top));
    });
  }

  testWidgets('horizontal runs across and vertical runs down', (tester) async {
    await pumpLook(tester, const DurationFull(value: sample, format: days));
    expect(
      tester.getCenter(find.text('2')).dy,
      tester.getCenter(find.text('3')).dy,
    );

    await pumpLook(
      tester,
      const DurationFull(value: sample, axis: Axis.vertical, format: days),
    );
    expect(
      tester.getCenter(find.text('2')).dx,
      moreOrLessEquals(tester.getCenter(find.text('3')).dx),
    );
  });

  testWidgets('horizontal wraps when there is too little room', (tester) async {
    await pumpLook(tester, const DurationFull(value: sample), width: 300);
    expect(tester.takeException(), isNull);
    expect(
      tester.getCenter(find.text('15')).dy,
      greaterThan(tester.getCenter(find.text('2')).dy),
    );
  });

  testWidgets('keeps a zero in between, and the sign on the first', (
    tester,
  ) async {
    await pumpLook(
      tester,
      const DurationFull(
        value: CalendarDuration(years: 1, days: 3, isNegative: true),
        format: DurationFormat(
          showWeeks: false,
          smallestUnit: DurationUnit.day,
        ),
      ),
    );
    expect(textsIn(tester), ['-1', 'year', '0', 'months', '3', 'days']);
  });
}
