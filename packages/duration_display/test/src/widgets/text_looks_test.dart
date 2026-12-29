// packages/duration_display/test/src/widgets/text_looks_test.dart

import 'package:duration_display/duration_display.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_look.dart';

void main() {
  const withZero = CalendarDuration(years: 1, days: 3);
  const negative = CalendarDuration(days: 3, hours: 4, isNegative: true);

  group('DurationThumbnail', () {
    Future<String> show(WidgetTester tester, Widget look) async {
      await pumpLook(tester, look);
      return textsIn(tester).single;
    }

    testWidgets('shows the two largest units by default', (tester) async {
      expect(
        await show(tester, const DurationThumbnail(value: sample)),
        '2y 3mo',
      );
    });

    testWidgets('shows up to maxUnits units', (tester) async {
      expect(
        await show(tester, const DurationThumbnail(value: sample, maxUnits: 1)),
        '2y',
      );
      expect(
        await show(tester, const DurationThumbnail(value: sample, maxUnits: 9)),
        '2y 3mo 1w 4d 6h 30m 15s',
      );
    });

    testWidgets('drops zeros without skipping to a later unit', (tester) async {
      expect(
        await show(tester, const DurationThumbnail(value: withZero)),
        '1y',
      );
    });

    testWidgets('shows zero and a negative duration', (tester) async {
      expect(
        await show(tester, const DurationThumbnail(value: CalendarDuration())),
        '0s',
      );
      expect(
        await show(tester, const DurationThumbnail(value: negative)),
        '-3d 4h',
      );
    });

    testWidgets('adds leading zeros when asked', (tester) async {
      expect(
        await show(
          tester,
          const DurationThumbnail(
            value: CalendarDuration(weeks: 2, days: 4, hours: 5),
            format: DurationFormat(showLeadingZeros: true),
          ),
        ),
        '0y 0mo 2w 4d',
      );
    });

    testWidgets('fits in a chip and in very little room', (tester) async {
      await pumpLook(
        tester,
        const Chip(label: DurationThumbnail(value: sample)),
      );
      expect(tester.takeException(), isNull);
      await pumpLook(tester, const DurationThumbnail(value: sample), width: 20);
      expect(tester.takeException(), isNull);
    });
  });

  group('DurationSentence', () {
    testWidgets('reads as a sentence, with singular and plural', (
      tester,
    ) async {
      await pumpLook(
        tester,
        const DurationSentence(
          value: sample,
          format: DurationFormat(smallestUnit: DurationUnit.day),
        ),
      );
      expect(textsIn(tester), ['2 years, 3 months, 1 week and 4 days']);
    });

    testWidgets('drops zeros', (tester) async {
      await pumpLook(tester, const DurationSentence(value: withZero));
      expect(textsIn(tester), ['1 year and 3 days']);
    });

    testWidgets('shows zero and a negative duration', (tester) async {
      await pumpLook(tester, const DurationSentence(value: CalendarDuration()));
      expect(textsIn(tester), ['0 seconds']);
      await pumpLook(tester, const DurationSentence(value: negative));
      expect(textsIn(tester), ['-3 days and 4 hours']);
    });
  });

  group('DurationHeadline', () {
    testWidgets('puts the largest unit first and the rest below', (
      tester,
    ) async {
      await pumpLook(
        tester,
        const DurationHeadline(
          value: sample,
          format: DurationFormat(smallestUnit: DurationUnit.day),
        ),
      );
      expect(textsIn(tester), ['2 years', '3 months, 1 week, 4 days']);
    });

    testWidgets('has no second line for a single unit', (tester) async {
      await pumpLook(
        tester,
        const DurationHeadline(value: CalendarDuration(years: 1)),
      );
      expect(textsIn(tester), ['1 year']);
    });

    testWidgets('shows the minus sign once', (tester) async {
      await pumpLook(tester, const DurationHeadline(value: negative));
      expect(textsIn(tester), ['-3 days', '4 hours']);
    });
  });
}
