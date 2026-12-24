// programs/p_log_tester/test/main_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p_log_tester/main.dart' as app;

void main() {
  group('main', () {
    testWidgets('runs the PLog demos and launches MainApp', (tester) async {
      app.main();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(app.MainApp), findsOneWidget);
    });
  });

  group('MainApp', () {
    // The runtime key forces a non-const instantiation. A const-only
    // instantiation leaves the constructor line unhit in LCOV.
    testWidgets('forwards its key', (tester) async {
      final key = UniqueKey();

      await tester.pumpWidget(app.MainApp(key: key));

      expect(find.byKey(key), findsOneWidget);
    });

    testWidgets('renders a black Scaffold', (tester) async {
      await tester.pumpWidget(app.MainApp(key: UniqueKey()));

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));

      expect(scaffold.backgroundColor, Colors.black);
    });

    testWidgets('renders centered white greeting text', (tester) async {
      await tester.pumpWidget(app.MainApp(key: UniqueKey()));

      final greeting = find.text('Hello World!');

      expect(
        find.ancestor(of: greeting, matching: find.byType(Center)),
        findsOneWidget,
      );
      expect(tester.widget<Text>(greeting).style?.color, Colors.white);
    });
  });
}
