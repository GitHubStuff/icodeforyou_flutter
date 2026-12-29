// packages/duration_display/test/src/widgets/pump_look.dart

import 'package:duration_display/duration_display.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 2 years, 3 months, 1 week, 4 days and 06:30:15.
const CalendarDuration sample = CalendarDuration(
  years: 2,
  months: 3,
  weeks: 1,
  days: 4,
  hours: 6,
  minutes: 30,
  seconds: 15,
);

/// Shows [look] in an app, in at most [width].
Future<void> pumpLook(
  WidgetTester tester,
  Widget look, {
  double width = 780,
  ThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
  double textScale = 1,
}) => tester.pumpWidget(
  MaterialApp(
    theme: theme,
    home: Scaffold(
      body: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: Directionality(
          textDirection: textDirection,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: Align(alignment: Alignment.topLeft, child: look),
            ),
          ),
        ),
      ),
    ),
  ),
);

/// Every text on screen, in the order in which it is built.
List<String> textsIn(WidgetTester tester) => [
  for (final text in tester.widgetList<RichText>(find.byType(RichText)))
    text.text.toPlainText(),
];
