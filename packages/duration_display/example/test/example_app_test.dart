// packages/duration_display/example/test/example_app_test.dart

import 'package:duration_display/duration_display.dart';
import 'package:duration_display_example/main.dart' as app;
import 'package:duration_display_example/src/example_page.dart';
import 'package:duration_display_example/src/live_examples.dart';
import 'package:duration_display_example/src/look_gallery.dart';
import 'package:duration_display_example/src/rate_control.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // Makes room for the whole page, so that every control can be tapped.
  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('shows the looks and follows compressAt', (tester) async {
    useTallScreen(tester);
    app.main();
    await tester.pump();
    expect(find.byType(DurationTicker), findsNWidgets(4));
    expect(find.text('2y 3mo'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<DurationUnit?>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('month').last);
    await tester.pumpAndSettle();
    expect(find.text('118w 6d'), findsOneWidget);
  });

  testWidgets('every look follows the rate of the clock', (tester) async {
    useTallScreen(tester);
    DateTime now() => tester.binding.clock.now().toLocal();
    await tester.pumpWidget(MaterialApp(home: ExamplePage(timeSource: now)));

    void expectSeconds(int seconds) {
      final looks = tester.widgetList<DurationLook>(
        find.descendant(
          of: find.byType(LookGallery),
          matching: find.bySubtype<DurationLook>(),
        ),
      );
      expect(looks, hasLength(9));
      expect({for (final look in looks) look.value.seconds}, {seconds});
    }

    Future<void> runAt(String rate) async {
      await tester.tap(
        find.descendant(
          of: find.byType(RateControl),
          matching: find.text(rate),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
    }

    expectSeconds(15);
    await tester.pump(const Duration(seconds: 4));
    expectSeconds(19);
    await runAt('2');
    expectSeconds(27);
    await runAt('-1');
    expectSeconds(23);
    await runAt('-0.5');
    expectSeconds(21);
    await runAt('1');
    expectSeconds(25);
  });

  testWidgets('every flag reaches the looks', (tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(const app.ExampleApp());
    DurationFormat format() =>
        tester.widget<DurationSentence>(find.byType(DurationSentence)).format;
    FilterChip weeks() =>
        tester.widget(find.widgetWithText(FilterChip, 'showWeeks'));

    await tester.tap(find.text('showLeadingZeros'));
    await tester.pumpAndSettle();
    expect(format().showLeadingZeros, isTrue);

    await tester.tap(find.text('showWeeks'));
    await tester.pumpAndSettle();
    expect(format().showWeeks, isFalse);
    await tester.tap(find.text('showWeeks'));
    await tester.pumpAndSettle();
    expect(format().showWeeks, isTrue);

    await tester.tap(find.byType(DropdownButton<DurationUnit?>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('week').last);
    await tester.pumpAndSettle();
    expect(format().smallestUnit, DurationUnit.week);
    expect(weeks().onSelected, isNull);
  });

  testWidgets('the live examples follow the time', (tester) async {
    useTallScreen(tester);
    final started = tester.binding.clock.now();
    DateTime clock() => DateTime(
      2026,
      12,
      31,
      23,
      50,
    ).add(tester.binding.clock.now().difference(started));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: LiveExamples(clock: clock)),
      ),
    );
    expect(find.text('0s'), findsOneWidget);
    expect(find.bySemanticsLabel('10 minutes'), findsOneWidget);
    expect(find.bySemanticsLabel('5 minutes'), findsOneWidget);
    expect(find.text('Time is up'), findsNothing);

    await tester.pump(const Duration(minutes: 5, seconds: 1));
    expect(find.text('5m 1s'), findsOneWidget);
    expect(find.text('Time is up'), findsOneWidget);
  });
}
