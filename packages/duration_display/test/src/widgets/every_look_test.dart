// packages/duration_display/test/src/widgets/every_look_test.dart

import 'package:duration_display/duration_display.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_look.dart';

class ShoutingLabels extends DurationLabels {
  const new();

  @override
  String negate(String text) => 'NOT ${text.toUpperCase()}';
}

void main() {
  const format = DurationFormat(smallestUnit: DurationUnit.day);
  final looks =
      <String, DurationLook Function(CalendarDuration, DurationLabels)>{
        'DurationThumbnail': (value, labels) => DurationThumbnail(
          value: value,
          maxUnits: 7,
          format: format,
          labels: labels,
        ),
        'DurationFull': (value, labels) =>
            DurationFull(value: value, format: format, labels: labels),
        'DurationBoard': (value, labels) =>
            DurationBoard(value: value, format: format, labels: labels),
        'DurationHeadline': (value, labels) =>
            DurationHeadline(value: value, format: format, labels: labels),
        'DurationSentence': (value, labels) =>
            DurationSentence(value: value, format: format, labels: labels),
        'DurationRings': (value, labels) =>
            DurationRings(value: value, format: format, labels: labels),
      };

  for (final MapEntry(key: name, value: build) in looks.entries) {
    group(name, () {
      testWidgets('is read out once, in full words', (tester) async {
        await pumpLook(tester, build(sample, const DurationLabels()));
        expect(
          find.bySemanticsLabel('2 years, 3 months, 1 week and 4 days'),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel('2'), findsNothing);
      });

      testWidgets('uses the given labels', (tester) async {
        const value = CalendarDuration(days: 1, isNegative: true);
        await pumpLook(tester, build(value, const ShoutingLabels()));
        expect(find.bySemanticsLabel('NOT 1 DAY'), findsOneWidget);
      });

      testWidgets('survives large text in a dark theme', (tester) async {
        await pumpLook(
          tester,
          build(sample, const DurationLabels()),
          width: 320,
          textScale: 2,
          theme: ThemeData.dark(),
        );
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('the thumbnail reads out only what it shows', (tester) async {
    await pumpLook(tester, const DurationThumbnail(value: sample));
    expect(find.bySemanticsLabel('2 years and 3 months'), findsOneWidget);
  });
}
