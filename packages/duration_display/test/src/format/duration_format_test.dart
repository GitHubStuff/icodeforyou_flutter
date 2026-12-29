// packages/duration_display/test/src/format/duration_format_test.dart

import 'package:duration_display/duration_display.dart';
import 'package:flutter_test/flutter_test.dart';

/// The visible parts as short text, such as `2week 4day`.
String show(CalendarDuration duration, DurationFormat format) {
  final visible = format.apply(duration);
  final parts = visible.parts.map((part) => '${part.value}${part.unit.name}');
  return '${visible.isNegative ? '-' : ''}${parts.join(' ')}';
}

void main() {
  const twoWeeks = CalendarDuration(
    weeks: 2,
    days: 4,
    hours: 6,
    minutes: 30,
    seconds: 15,
  );

  group('showLeadingZeros', () {
    test('is off by default', () {
      expect(
        show(twoWeeks, const DurationFormat()),
        '2week 4day 6hour 30minute 15second',
      );
    });

    test('shows every zero on the left when on', () {
      expect(
        show(twoWeeks, const DurationFormat(showLeadingZeros: true)),
        '0year 0month 2week 4day 6hour 30minute 15second',
      );
    });

    test('off keeps the zeros further right', () {
      const duration = CalendarDuration(years: 1, days: 3);
      expect(
        show(duration, const DurationFormat(smallestUnit: DurationUnit.hour)),
        '1year 0month 0week 3day 0hour',
      );
    });

    test('off still shows the smallest unit of zero', () {
      expect(show(const CalendarDuration(), const DurationFormat()), '0second');
      expect(
        show(
          const CalendarDuration(minutes: 5),
          const DurationFormat(smallestUnit: DurationUnit.day),
        ),
        '0day',
      );
    });
  });

  group('compressAt', () {
    final duration = CalendarDuration.between(
      DateTime.utc(2024),
      DateTime.utc(2026, 4, 8),
    );

    test('shows the examples in the design spec', () {
      const expected = {
        null: '2year 3month 1week 0day',
        DurationUnit.year: '27month 1week 0day',
        DurationUnit.month: '118week 2day',
        DurationUnit.week: '828day',
      };
      for (final MapEntry(key: unit, value: text) in expected.entries) {
        final format = DurationFormat(
          compressAt: unit,
          smallestUnit: DurationUnit.day,
        );
        expect(show(duration, format), text);
      }
      expect(
        show(
          duration,
          const DurationFormat(
            compressAt: DurationUnit.day,
            smallestUnit: DurationUnit.hour,
          ),
        ),
        '19872hour',
      );
    });

    test('leaves out the compressed units, even with leading zeros on', () {
      expect(
        show(
          const CalendarDuration(hours: 1),
          const DurationFormat(
            showLeadingZeros: true,
            compressAt: DurationUnit.month,
            smallestUnit: DurationUnit.hour,
          ),
        ),
        '0week 0day 1hour',
      );
    });

    test('goes straight to days when weeks are hidden', () {
      expect(
        show(
          duration,
          const DurationFormat(
            showWeeks: false,
            compressAt: DurationUnit.month,
            smallestUnit: DurationUnit.day,
          ),
        ),
        '828day',
      );
    });

    test('must be larger than the smallest unit', () {
      for (final unit in [DurationUnit.day, DurationUnit.hour]) {
        final format = DurationFormat(
          compressAt: unit,
          smallestUnit: DurationUnit.day,
        );
        expect(() => format.apply(duration), throwsArgumentError);
      }
      expect(
        () =>
            const DurationFormat(compressAt: DurationUnit.second)
                .apply(duration),
        throwsArgumentError,
      );
    });
  });

  group('showWeeks', () {
    test('off counts weeks as days', () {
      expect(
        show(
          twoWeeks,
          const DurationFormat(
            showWeeks: false,
            smallestUnit: DurationUnit.day,
          ),
        ),
        '18day',
      );
    });

    test('cannot be off when the week is the smallest unit', () {
      expect(
        () => const DurationFormat(
          showWeeks: false,
          smallestUnit: DurationUnit.week,
        ).apply(twoWeeks),
        throwsArgumentError,
      );
    });
  });

  group('the minus sign', () {
    const negative = CalendarDuration(days: 3, hours: 4, isNegative: true);

    test('shows for a negative duration', () {
      expect(
        show(negative, const DurationFormat(smallestUnit: DurationUnit.hour)),
        '-3day 4hour',
      );
    });

    test('is dropped when only zeros are visible', () {
      expect(
        show(negative, const DurationFormat(smallestUnit: DurationUnit.month)),
        '0month',
      );
    });
  });

  test('equal flags are equal, and every flag counts', () {
    const all = [
      DurationFormat(),
      DurationFormat(showLeadingZeros: true),
      DurationFormat(showWeeks: false),
      DurationFormat(compressAt: DurationUnit.month),
      DurationFormat(smallestUnit: DurationUnit.day),
    ];
    expect(all.toSet(), hasLength(all.length));
    // Built at run time, so that it is not the same constant.
    final copy = DurationFormat(showWeeks: DateTime.now().year < 0);
    expect(copy, all[2]);
    expect(copy.hashCode, all[2].hashCode);
  });
}
