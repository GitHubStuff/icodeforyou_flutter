// packages/duration_display/test/src/widgets/duration_rings_test.dart

import 'package:duration_display/duration_display.dart';
import 'package:duration_display/src/widgets/duration_rings.dart'
    show RingPainter;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_look.dart';

void main() {
  List<double> fillsIn(WidgetTester tester) => [
    for (final paint in tester.widgetList<CustomPaint>(
      find.byType(CustomPaint),
    ))
      if (paint.painter case RingPainter(:final fill)) fill,
  ];

  testWidgets('shows a captioned ring for each unit', (tester) async {
    await pumpLook(tester, const DurationRings(value: sample));
    expect(fillsIn(tester), hasLength(7));
    expect(textsIn(tester).take(4), ['2', 'years', '3', 'months']);
  });

  testWidgets('fits large numbers, large text and little room', (tester) async {
    await pumpLook(
      tester,
      const DurationRings(
        value: CalendarDuration(seconds: 123456789, isNegative: true),
      ),
      width: 180,
      textScale: 3,
    );
    expect(tester.takeException(), isNull);
  });

  test('the ring repaints only when something changes', () {
    const color = Color(0xFF000000);
    const other = Color(0xFFFFFFFF);
    const ring = RingPainter(fill: 0.5, color: color, trackColor: other);
    bool repaints(RingPainter old) => ring.shouldRepaint(old);

    expect(
      repaints(const RingPainter(fill: 0.5, color: color, trackColor: other)),
      isFalse,
    );
    expect(
      repaints(const RingPainter(fill: 0.6, color: color, trackColor: other)),
      isTrue,
    );
    expect(
      repaints(const RingPainter(fill: 0.5, color: other, trackColor: other)),
      isTrue,
    );
    expect(
      repaints(const RingPainter(fill: 0.5, color: color, trackColor: color)),
      isTrue,
    );
  });
}
