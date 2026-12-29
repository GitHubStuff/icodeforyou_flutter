// packages/duration_display/test/src/model/duration_unit_test.dart

import 'package:duration_display/duration_display.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('units are declared largest to smallest', () {
    expect(DurationUnit.values, const [
      DurationUnit.year,
      DurationUnit.month,
      DurationUnit.week,
      DurationUnit.day,
      DurationUnit.hour,
      DurationUnit.minute,
      DurationUnit.second,
    ]);
  });

  test('isLargerThan compares sizes', () {
    expect(DurationUnit.year.isLargerThan(DurationUnit.month), isTrue);
    expect(DurationUnit.month.isLargerThan(DurationUnit.year), isFalse);
    expect(DurationUnit.day.isLargerThan(DurationUnit.day), isFalse);
  });
}
