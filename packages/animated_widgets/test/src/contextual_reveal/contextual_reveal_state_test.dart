// packages/animated_widgets/test/src/contextual_reveal/contextual_reveal_state_test.dart

import 'package:animated_widgets/src/contextual_reveal/contextual_reveal.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(Widget child) => MaterialApp(home: Scaffold(body: child));

  Widget reveal({
    ContextualPosition doublePosition = ContextualPosition.modal,
  }) {
    return ContextualReveal(
      body: const Text('body'),
      tapChild: const Text('tap'),
      longChild: const Text('long'),
      doubleChild: const Text('double'),
      doublePosition: doublePosition,
    );
  }

  Future<void> singleTap(WidgetTester tester, Offset at) async {
    await tester.tapAt(at);
    // Let the tap win the arena against the double-tap recognizer.
    await tester.pump(kDoubleTapTimeout);
  }

  Future<void> doubleTap(WidgetTester tester, Offset at) async {
    await tester.tapAt(at);
    await tester.pump(kDoubleTapMinTime);
    await tester.tapAt(at);
    await tester.pump();
  }

  group('ContextualReveal gestures', () {
    testWidgets('mounts and shows the body', (tester) async {
      await tester.pumpWidget(host(reveal()));

      expect(find.text('body'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('tap reveals the tap child and the timer dismisses it', (
      tester,
    ) async {
      await tester.pumpWidget(host(reveal()));
      final center = tester.getCenter(find.text('body'));

      await singleTap(tester, center);
      await tester.pump(const Duration(milliseconds: 300)); // finish fade-in

      expect(find.text('tap'), findsOneWidget);

      // Past the 750ms show window: timer fires -> fade-out -> remove.
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();

      expect(find.text('tap'), findsNothing);
    });

    testWidgets('a second tap is ignored while the popover is visible', (
      tester,
    ) async {
      await tester.pumpWidget(host(reveal()));
      final center = tester.getCenter(find.text('body'));

      await singleTap(tester, center);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('tap'), findsOneWidget);

      await singleTap(tester, center); // isVisible -> early return
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('tap'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
    });

    testWidgets('long press reveals; release dismisses', (tester) async {
      await tester.pumpWidget(host(reveal()));
      final center = tester.getCenter(find.text('body'));

      final gesture = await tester.startGesture(center);
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 250)); // fade-in
      expect(find.text('long'), findsOneWidget);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('long'), findsNothing);
    });

    testWidgets('double-tap popover dismisses via barrier and close button', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(reveal(doublePosition: ContextualPosition.popover)),
      );
      final center = tester.getCenter(find.text('body'));

      // Cycle one: dismiss by tapping the interactive barrier region.
      await doubleTap(tester, center);
      await tester.pumpAndSettle();
      expect(find.text('double'), findsOneWidget);

      await tester.tapAt(const Offset(700, 500));
      await tester.pumpAndSettle();
      expect(find.text('double'), findsNothing);

      // Cycle two: dismiss by tapping the close button in the wrapper.
      await doubleTap(tester, center);
      await tester.pumpAndSettle();
      expect(find.text('double'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('double'), findsNothing);
    });

    testWidgets('double-tap modal shows a dialog and closes it', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(reveal(doublePosition: ContextualPosition.modal)),
      );
      final center = tester.getCenter(find.text('body'));

      await doubleTap(tester, center);
      await tester.pumpAndSettle();
      expect(find.text('double'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('double'), findsNothing);
    });

    testWidgets('double-tap bottom sheet shows a sheet and closes it', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(reveal(doublePosition: ContextualPosition.bottomSheet)),
      );
      final center = tester.getCenter(find.text('body'));

      await doubleTap(tester, center);
      await tester.pumpAndSettle();
      expect(find.text('double'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('double'), findsNothing);
    });

    testWidgets('double-tap push navigates to a new route', (tester) async {
      await tester.pumpWidget(
        host(reveal(doublePosition: ContextualPosition.push)),
      );
      final center = tester.getCenter(find.text('body'));

      await doubleTap(tester, center);
      await tester.pumpAndSettle();

      expect(find.text('double'), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
    });

    // Regression: the tap's show timer kept running when another gesture
    // took over the shared popover, and dismissed that gesture's content.
    testWidgets(
      'a long press during the tap popover is not dismissed by the tap timer',
      (tester) async {
        await tester.pumpWidget(host(reveal()));
        final center = tester.getCenter(find.text('body'));

        await singleTap(tester, center); // 750ms show timer starts
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('tap'), findsOneWidget);

        final gesture = await tester.startGesture(center);
        await tester.pump(
          kLongPressTimeout + const Duration(milliseconds: 100),
        );
        expect(find.text('long'), findsOneWidget);
        expect(find.text('tap'), findsNothing);

        // Hold well past the tap's show window and its fade-out.
        await tester.pump(const Duration(milliseconds: 1500));
        await tester.pumpAndSettle();
        expect(find.text('long'), findsOneWidget);

        await gesture.up();
        await tester.pumpAndSettle();
        expect(find.text('long'), findsNothing);
      },
    );

    testWidgets(
      'a double-tap popover during the tap popover is not dismissed by the '
      'tap timer',
      (tester) async {
        await tester.pumpWidget(
          host(reveal(doublePosition: ContextualPosition.popover)),
        );
        final center = tester.getCenter(find.text('body'));

        await singleTap(tester, center); // 750ms show timer starts
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('tap'), findsOneWidget);

        await doubleTap(tester, center);
        await tester.pump();
        expect(find.text('double'), findsOneWidget);
        expect(find.text('tap'), findsNothing);

        // Well past the tap's show window and its fade-out.
        await tester.pump(const Duration(milliseconds: 1500));
        await tester.pumpAndSettle();
        expect(find.text('double'), findsOneWidget);

        // Still interactive: the close button dismisses it.
        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();
        expect(find.text('double'), findsNothing);
      },
    );

    testWidgets(
      'a double-tap modal leaves the tap popover on its own timer',
      (tester) async {
        await tester.pumpWidget(host(reveal()));
        final center = tester.getCenter(find.text('body'));

        await singleTap(tester, center);
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('tap'), findsOneWidget);

        await doubleTap(tester, center);
        await tester.pump(const Duration(milliseconds: 1500));
        await tester.pumpAndSettle();

        expect(find.text('double'), findsOneWidget);
        expect(find.text('tap'), findsNothing);
      },
    );

    testWidgets('dispose cancels a pending tap timer', (tester) async {
      await tester.pumpWidget(host(reveal()));
      final center = tester.getCenter(find.text('body'));

      await singleTap(tester, center); // schedules the show timer
      await tester.pumpWidget(const SizedBox()); // dispose mid-flight

      expect(tester.takeException(), isNull);
    });
  });

  group('ContextualReveal theme changes', () {
    const firstShade = Color(0xFF112233);
    const secondShade = Color(0xFF445566);

    ThemeData themed(Color shade) => ThemeData(
      extensions: [
        const ContextualRevealLight().copyWith(popoverBackgroundShade: shade),
      ],
    );

    // A plain Theme switches at once; MaterialApp.theme would animate.
    Widget themedHost(ThemeData theme, {Widget? child}) => MaterialApp(
      home: Theme(
        data: theme,
        child: Scaffold(
          body: child ?? reveal(doublePosition: ContextualPosition.popover),
        ),
      ),
    );

    Color popoverColor(WidgetTester tester, String text) => tester
        .widget<Material>(
          find
              .ancestor(of: find.text(text), matching: find.byType(Material))
              .first,
        )
        .color!;

    // Regression: every dependency change built a new popover object, so
    // the entry already on screen could never be removed again.
    testWidgets(
      'a visible popover survives a theme change and can still be dismissed',
      (tester) async {
        await tester.pumpWidget(themedHost(themed(firstShade)));
        final center = tester.getCenter(find.text('body'));

        await doubleTap(tester, center);
        await tester.pumpAndSettle();
        expect(find.text('double'), findsOneWidget);
        expect(popoverColor(tester, 'double'), firstShade);

        await tester.pumpWidget(themedHost(themed(secondShade)));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('double'), findsOneWidget);
        expect(popoverColor(tester, 'double'), secondShade);

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();
        expect(find.text('double'), findsNothing);
      },
    );

    testWidgets(
      'the tap timer still dismisses the popover after a theme change',
      (tester) async {
        await tester.pumpWidget(themedHost(themed(firstShade)));
        final center = tester.getCenter(find.text('body'));

        await singleTap(tester, center);
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('tap'), findsOneWidget);

        await tester.pumpWidget(themedHost(themed(secondShade)));
        await tester.pump();
        expect(popoverColor(tester, 'tap'), secondShade);

        await tester.pump(const Duration(milliseconds: 1500));
        await tester.pumpAndSettle();
        expect(find.text('tap'), findsNothing);
      },
    );

    testWidgets(
      'disposing after a theme change removes the visible popover',
      (tester) async {
        await tester.pumpWidget(themedHost(themed(firstShade)));
        final center = tester.getCenter(find.text('body'));

        await doubleTap(tester, center);
        await tester.pumpAndSettle();
        await tester.pumpWidget(themedHost(themed(secondShade)));
        await tester.pumpAndSettle();
        expect(find.text('double'), findsOneWidget);

        // The Navigator's overlay outlives the ContextualReveal.
        await tester.pumpWidget(
          themedHost(themed(secondShade), child: const SizedBox()),
        );
        await tester.pumpAndSettle();

        expect(find.text('double'), findsNothing);
      },
    );

    testWidgets(
      'a theme change while hidden styles the next popover',
      (tester) async {
        await tester.pumpWidget(themedHost(themed(firstShade)));
        await tester.pumpWidget(themedHost(themed(secondShade)));
        final center = tester.getCenter(find.text('body'));

        await doubleTap(tester, center);
        await tester.pumpAndSettle();

        expect(popoverColor(tester, 'double'), secondShade);
      },
    );
  });
}
