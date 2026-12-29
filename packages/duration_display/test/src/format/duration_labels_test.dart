// packages/duration_display/test/src/format/duration_labels_test.dart

import 'package:duration_display/duration_display.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const labels = DurationLabels();

  test('has a symbol, abbreviation and name for every unit', () {
    const units = DurationUnit.values;
    expect(units.map(labels.symbol), ['y', 'mo', 'w', 'd', 'h', 'm', 's']);
    expect(units.map(labels.abbreviation), [
      'yr',
      'mo',
      'wk',
      'day',
      'hr',
      'min',
      'sec',
    ]);
    expect(units.map((unit) => labels.name(unit, 1)).first, 'year');
    expect(units.map((unit) => labels.name(unit, 0)).last, 'seconds');
  });

  test('join puts "and" before the last item', () {
    expect(labels.join([]), '');
    expect(labels.join(['a']), 'a');
    expect(labels.join(['a', 'b']), 'a and b');
    expect(labels.join(['a', 'b', 'c']), 'a, b and c');
  });

  test('describe says zero and minus in words', () {
    const format = DurationFormat();
    expect(
      labels.describe(format.apply(const CalendarDuration())),
      '0 seconds',
    );
    expect(
      labels.describe(
        format.apply(const CalendarDuration(hours: 1, isNegative: true)),
      ),
      'minus 1 hour',
    );
  });
}
