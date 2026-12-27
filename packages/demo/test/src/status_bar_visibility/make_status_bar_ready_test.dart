// packages/demo/test/src/status_bar_visibility/make_status_bar_ready_test.dart

import 'package:demo/demo.dart'
    show MakeStatusBarReady, StatusBarVisibilityDemo;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:status_bar_visibility/status_bar_visibility.dart'
    show StatusBarVisibility;

Future<void> _pumpGate(WidgetTester tester) {
  // Constructed at runtime so the constructor counts towards coverage.
  // ignore: prefer_const_constructors
  final Widget gate = MakeStatusBarReady();
  return tester.pumpWidget(MaterialApp(home: Scaffold(body: gate)));
}

StatusBarVisibilityDemo _demo(WidgetTester tester) =>
    tester.widget<StatusBarVisibilityDemo>(
      find.byType(StatusBarVisibilityDemo),
    );

void main() {
  // StatusBarVisibility keeps its state per process, so isolate each test.
  setUp(() => StatusBarVisibility().reset());
  tearDown(() => StatusBarVisibility().reset());

  group('MakeStatusBarReady', () {
    testWidgets('hands a StatusBarVisibility to a centred demo', (
      tester,
    ) async {
      await _pumpGate(tester);

      expect(_demo(tester).controller, isA<StatusBarVisibility>());
      expect(
        find.ancestor(
          of: find.byType(StatusBarVisibilityDemo),
          matching: find.descendant(
            of: find.byType(MakeStatusBarReady),
            matching: find.byType(Center),
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('does not initialize the controller', (tester) async {
      await _pumpGate(tester);

      expect(_demo(tester).controller.isInitialized(), isFalse);
      expect(find.text('Not Initialized'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps the same controller across rebuilds', (tester) async {
      await _pumpGate(tester);
      final first = _demo(tester).controller;

      await _pumpGate(tester);

      expect(_demo(tester).controller, same(first));
    });
  });
}
