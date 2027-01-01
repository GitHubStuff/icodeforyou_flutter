// packages/sqlite_viewer/test/src/widgets/sql_command_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite_viewer/sqlite_viewer.dart';

import '../../helpers/test_helpers.dart';

void main() {
  group('SqlCommand', () {
    late List<String> executed;

    setUp(() => executed = []);

    final buttonFinder = find.widgetWithText(
      ElevatedButton,
      'Enter SQL commands',
    );
    final dialogFinder = find.byType(AlertDialog);
    final editorFinder = find.byType(TextField);
    final runFinder = find.widgetWithText(FilledButton, 'Run');
    final cancelFinder = find.widgetWithText(TextButton, 'Cancel');

    Future<void> pumpCommand(WidgetTester tester, {String? initialQuery}) {
      return tester.pumpWidget(
        testableWidgetWithScaffold(
          SqlCommand(onExecute: executed.add, initialQuery: initialQuery),
        ),
      );
    }

    Future<void> openEditor(WidgetTester tester, {String? initialQuery}) async {
      await pumpCommand(tester, initialQuery: initialQuery);
      await tester.tap(buttonFinder);
      await tester.pumpAndSettle();
    }

    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(editorFinder, text);
      await tester.pump();
    }

    bool runEnabled(WidgetTester tester) =>
        tester.widget<FilledButton>(runFinder).onPressed != null;

    String? errorText(WidgetTester tester) =>
        tester.widget<TextField>(editorFinder).decoration?.errorText;

    testWidgets('can be constructed at runtime', (tester) async {
      await pumpCommand(tester);

      expect(find.byType(SqlCommand), findsOneWidget);
    });

    testWidgets('renders an enabled ElevatedButton with a bold 18pt label', (
      tester,
    ) async {
      await pumpCommand(tester);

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
      expect(dialogFinder, findsNothing);
    });

    // Regression: `onPressed` used to be an empty TO-DO, so nothing in the
    // UI could ever run a query.
    testWidgets('tapping the button opens an empty query editor', (
      tester,
    ) async {
      await openEditor(tester);

      expect(dialogFinder, findsOneWidget);
      expect(find.text('Run a query'), findsOneWidget);
      expect(editorFinder, findsOneWidget);
      expect(tester.widget<TextField>(editorFinder).controller!.text, isEmpty);
      expect(errorText(tester), isNull);
      expect(runEnabled(tester), isFalse);
      expect(executed, isEmpty);
    });

    testWidgets('opens on the nearest navigator, not the root one', (
      tester,
    ) async {
      final nestedKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          home: Navigator(
            key: nestedKey,
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) =>
                  Scaffold(body: SqlCommand(onExecute: executed.add)),
            ),
          ),
        ),
      );

      await tester.tap(buttonFinder);
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: find.byKey(nestedKey), matching: dialogFinder),
        findsOneWidget,
      );
    });

    testWidgets('Run hands the trimmed query to onExecute and closes', (
      tester,
    ) async {
      await openEditor(tester);

      await type(tester, '  SELECT * FROM users  ');
      expect(errorText(tester), isNull);
      expect(runEnabled(tester), isTrue);

      await tester.tap(runFinder);
      await tester.pumpAndSettle();

      expect(executed, ['SELECT * FROM users']);
      expect(dialogFinder, findsNothing);
    });

    testWidgets('an invalid query shows why and cannot be run', (tester) async {
      await openEditor(tester);

      await type(tester, 'DROP TABLE users');

      expect(errorText(tester), 'Only SELECT and WITH statements are allowed');
      expect(runEnabled(tester), isFalse);

      await tester.tap(runFinder, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(executed, isEmpty);
      expect(dialogFinder, findsOneWidget);
    });

    testWidgets('a write hidden behind a WITH clause cannot be run', (
      tester,
    ) async {
      await openEditor(tester);

      await type(tester, 'WITH x AS (SELECT 1) DELETE FROM users');

      expect(
        errorText(tester),
        'A WITH clause must be followed by a SELECT statement',
      );
      expect(runEnabled(tester), isFalse);
    });

    testWidgets('fixing an invalid query clears the error and enables Run', (
      tester,
    ) async {
      await openEditor(tester);

      await type(tester, 'DROP TABLE users');
      expect(runEnabled(tester), isFalse);

      await type(tester, 'SELECT 1');
      expect(errorText(tester), isNull);
      expect(runEnabled(tester), isTrue);
    });

    testWidgets('whitespace only shows no error and cannot be run', (
      tester,
    ) async {
      await openEditor(tester);

      await type(tester, '   \n  ');

      expect(errorText(tester), isNull);
      expect(runEnabled(tester), isFalse);
    });

    testWidgets('Cancel closes the editor without calling onExecute', (
      tester,
    ) async {
      await openEditor(tester);
      await type(tester, 'SELECT 1');

      await tester.tap(cancelFinder);
      await tester.pumpAndSettle();

      expect(executed, isEmpty);
      expect(dialogFinder, findsNothing);
    });

    testWidgets('dismissing the editor does not call onExecute', (
      tester,
    ) async {
      await openEditor(tester);
      await type(tester, 'SELECT 1');

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(executed, isEmpty);
      expect(dialogFinder, findsNothing);
    });

    testWidgets('starts with initialQuery, ready to run again', (tester) async {
      await openEditor(tester, initialQuery: 'SELECT name FROM users');

      expect(
        tester.widget<TextField>(editorFinder).controller!.text,
        'SELECT name FROM users',
      );
      expect(runEnabled(tester), isTrue);

      await tester.tap(runFinder);
      await tester.pumpAndSettle();

      expect(executed, ['SELECT name FROM users']);
    });

    testWidgets('the editor can be opened again after a run', (tester) async {
      await openEditor(tester);
      await type(tester, 'SELECT 1');
      await tester.tap(runFinder);
      await tester.pumpAndSettle();

      await tester.tap(buttonFinder);
      await tester.pumpAndSettle();
      await type(tester, 'SELECT 2');
      await tester.tap(runFinder);
      await tester.pumpAndSettle();

      expect(executed, ['SELECT 1', 'SELECT 2']);
    });
  });
}
