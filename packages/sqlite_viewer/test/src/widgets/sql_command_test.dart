// packages/sqlite_viewer/test/src/widgets/sql_command_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite_viewer/sqlite_viewer.dart';

import '../../helpers/test_helpers.dart';

void main() {
  group('SqlCommand', () {
    testWidgets('can be constructed at runtime', (tester) async {
      // Constructed without const on purpose: a const invocation is
      // evaluated at compile time, so the constructor never runs and
      // LCOV reports it as unhit.
      await tester.pumpWidget(
        testableWidgetWithScaffold(
          // ignore: prefer_const_constructors
          SqlCommand(),
        ),
      );

      expect(find.byType(SqlCommand), findsOneWidget);
    });

    testWidgets('renders an enabled ElevatedButton with a bold 18pt label', (
      tester,
    ) async {
      await tester.pumpWidget(
        testableWidgetWithScaffold(const SqlCommand()),
      );

      final button = tester.widget<ElevatedButton>(
        find.byType(ElevatedButton),
      );
      expect(button.onPressed, isNotNull);

      final label = tester.widget<Text>(
        find.descendant(
          of: find.byType(ElevatedButton),
          matching: find.text('Enter SQL commands'),
        ),
      );
      expect(label.style?.fontSize, 18);
      expect(label.style?.fontWeight, FontWeight.bold);
    });

    testWidgets('tapping the button changes nothing while the popover editor '
        'is not implemented', (tester) async {
      await tester.pumpWidget(
        testableWidgetWithScaffold(const SqlCommand()),
      );

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ElevatedButton), findsOneWidget);
      expect(find.text('Enter SQL commands'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });
  });
}
