// packages/duration_display/test/src/format/ring_fill_test.dart

import 'package:duration_display/duration_display.dart';
import 'package:duration_display/src/format/ring_fill.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  double fill(
    DurationUnit unit,
    int value, [
    DurationFormat format = const DurationFormat(),
  ]) => ringFill((unit: unit, value: value), format);

  test('fills toward the next larger unit', () {
    expect(fill(DurationUnit.month, 3), 3 / 12);
    expect(fill(DurationUnit.week, 1), closeTo(7 / 30.44, 0.001));
    expect(fill(DurationUnit.day, 4), 4 / 7);
    expect(fill(DurationUnit.hour, 6), 6 / 24);
    expect(fill(DurationUnit.minute, 30), 30 / 60);
    expect(fill(DurationUnit.second, 15), 15 / 60);
  });

  test('fills days toward a month when weeks are hidden', () {
    const noWeeks = DurationFormat(showWeeks: false);
    expect(fill(DurationUnit.day, 15, noWeeks), closeTo(15 / 30.44, 0.001));
  });

  test('is full for the largest unit, and empty for zero', () {
    const weeks = DurationFormat(compressAt: DurationUnit.month);
    expect(fill(DurationUnit.year, 2), 1);
    expect(fill(DurationUnit.week, 1, weeks), 1);
    expect(fill(DurationUnit.year, 0), 0);
    expect(fill(DurationUnit.day, 0), 0);
  });

  test('never goes past full', () {
    expect(fill(DurationUnit.minute, 90), 1);
  });
}
