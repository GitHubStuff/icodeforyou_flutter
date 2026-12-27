// packages/contextual_reveal/test/src/contextual_reveal_test.dart
//
// The widget's constructors are const. A const call is evaluated by the
// compiler and records no coverage hit, so these tests build widgets at
// run time on purpose.
// ignore_for_file: prefer_const_constructors
import 'package:contextual_reveal/contextual_reveal.dart'
    show ContextualReveal, ContextualRevealPresentation, ContextualRevealTheme;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/reveal_harness.dart';

void main() {
  final defaults = ContextualRevealTheme.light();

  group('ContextualReveal', () {
    testWidgets('shows only its child until a gesture arrives', (
      tester,
    ) async {
      await tester.pumpWidget(buildHost());

      expect(anchor, findsOneWidget);
      expect(find.text(tapLabel), findsNothing);
      expect(find.text(longPressLabel), findsNothing);
      expect(find.text(doubleTapLabel), findsNothing);
    });

    group('tap', () {
      testWidgets('reveals the tap content in a passive popover', (
        tester,
      ) async {
        await tester.pumpWidget(buildHost());

        await tapAnchor(tester);

        expect(find.text(tapLabel), findsOneWidget);
        expect(closeControl, findsNothing);
        expect(find.text(longPressLabel), findsNothing);
        expect(find.text(doubleTapLabel), findsNothing);
      });

      testWidgets('dismisses the tap content once the dwell has passed', (
        tester,
      ) async {
        await tester.pumpWidget(buildHost());
        await tapAnchor(tester);

        await tester.pump(const Duration(milliseconds: 600));
        expect(find.text(tapLabel), findsOneWidget);

        await tester.pump(defaults.tapDwellDuration);
        await tester.pumpAndSettle();
        expect(find.text(tapLabel), findsNothing);
      });

      testWidgets('ignores a tap while the popover is on screen', (
        tester,
      ) async {
        await tester.pumpWidget(buildHost());
        await tapAnchor(tester);

        await tapAnchor(tester);
        expect(find.text(tapLabel), findsOneWidget);

        // 400 ms of the first tap's dwell has passed. A restarted dwell
        // would keep the content on screen beyond the next 400 ms.
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(find.text(tapLabel), findsNothing);
      });

      testWidgets('reveals the tap content again after it was dismissed', (
        tester,
      ) async {
        await tester.pumpWidget(buildHost());
        await tapAnchor(tester);
        await tester.pump(defaults.tapDwellDuration);
        await tester.pumpAndSettle();

        await tapAnchor(tester);

        expect(find.text(tapLabel), findsOneWidget);
      });
    });

    group('long press', () {
      testWidgets('reveals the long-press content while the press is held', (
        tester,
      ) async {
        await tester.pumpWidget(buildHost());

        final gesture = await pressAnchor(tester);
        expect(find.text(longPressLabel), findsOneWidget);
        expect(closeControl, findsNothing);

        await tester.pump(const Duration(seconds: 5));
        expect(find.text(longPressLabel), findsOneWidget);

        await gesture.up();
        await tester.pumpAndSettle();
        expect(find.text(longPressLabel), findsNothing);
      });

      testWidgets('takes the popover over from the tap content', (
        tester,
      ) async {
        await tester.pumpWidget(buildHost());
        await tapAnchor(tester);

        final gesture = await pressAnchor(tester);
        expect(find.text(tapLabel), findsNothing);
        expect(find.text(longPressLabel), findsOneWidget);

        // The tap's dwell would have ended by now. Its timer must not
        // dismiss the long-press content.
        await tester.pump(defaults.tapDwellDuration);
        await tester.pumpAndSettle();
        expect(find.text(longPressLabel), findsOneWidget);

        await gesture.up();
        await tester.pumpAndSettle();
        expect(find.text(longPressLabel), findsNothing);
      });
    });

    group('double tap', () {
      testWidgets('presents the content in a dialog by default', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: ContextualReveal(
                  tapContent: Text(tapLabel),
                  longPressContent: Text(longPressLabel),
                  doubleTapContent: Text(doubleTapLabel),
                  child: Text(anchorLabel),
                ),
              ),
            ),
          ),
        );

        await doubleTapAnchor(tester);

        expect(find.text(doubleTapLabel), findsOneWidget);
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.byType(BackButton), findsNothing);
        expect(
          tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).color,
          defaults.barrierColor,
        );
      });

      testWidgets('uses the theme barrier colour for the dialog', (
        tester,
      ) async {
        const barrier = Color(0xFF00FF00);
        await tester.pumpWidget(
          buildHost(theme: defaults.copyWith(barrierColor: barrier)),
        );

        await doubleTapAnchor(tester);

        expect(
          tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).color,
          barrier,
        );
      });

      testWidgets('dismisses the dialog from its close control', (
        tester,
      ) async {
        await tester.pumpWidget(buildHost());
        await doubleTapAnchor(tester);

        await tester.tap(closeControl);
        await tester.pumpAndSettle();

        expect(find.text(doubleTapLabel), findsNothing);
        expect(anchor, findsOneWidget);
      });

      testWidgets('presents the content in a bottom sheet', (tester) async {
        const surface = Color(0xFF0000FF);
        await tester.pumpWidget(
          buildHost(
            presentation: .bottomSheet,
            theme: defaults.copyWith(surfaceColor: surface),
          ),
        );

        await doubleTapAnchor(tester);

        expect(find.byType(BottomSheet), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.text(doubleTapLabel),
          ),
          findsOneWidget,
        );
        expect(
          tester.widget<BottomSheet>(find.byType(BottomSheet)).backgroundColor,
          surface,
        );
      });

      testWidgets('dismisses the bottom sheet from its close control', (
        tester,
      ) async {
        await tester.pumpWidget(buildHost(presentation: .bottomSheet));
        await doubleTapAnchor(tester);

        await tester.tap(closeControl);
        await tester.pumpAndSettle();

        expect(find.byType(BottomSheet), findsNothing);
        expect(find.text(doubleTapLabel), findsNothing);
      });

      testWidgets('presents the content on a pushed page', (tester) async {
        await tester.pumpWidget(buildHost(presentation: .page));

        await doubleTapAnchor(tester);

        expect(find.text(doubleTapLabel), findsOneWidget);
        expect(find.byType(BackButton), findsOneWidget);
        expect(anchor, findsNothing);
      });

      testWidgets('presents the content in an interactive popover', (
        tester,
      ) async {
        await tester.pumpWidget(buildHost(presentation: .popover));

        await doubleTapAnchor(tester);

        expect(find.text(doubleTapLabel), findsOneWidget);
        expect(closeControl, findsOneWidget);
        expect(find.byType(BottomSheet), findsNothing);
        expect(anchor, findsOneWidget);
      });

      testWidgets('dismisses the popover from its close control', (
        tester,
      ) async {
        await tester.pumpWidget(buildHost(presentation: .popover));
        await doubleTapAnchor(tester);

        await tester.tap(closeControl);
        await tester.pumpAndSettle();

        expect(find.text(doubleTapLabel), findsNothing);
      });

      testWidgets('takes the popover over from the tap content', (
        tester,
      ) async {
        await tester.pumpWidget(buildHost(presentation: .popover));
        await tapAnchor(tester);

        await doubleTapAnchor(tester);
        expect(find.text(tapLabel), findsNothing);
        expect(find.text(doubleTapLabel), findsOneWidget);

        // The tap's dwell would have ended by now. Its timer must not
        // dismiss the double-tap content.
        await tester.pump(defaults.tapDwellDuration);
        await tester.pumpAndSettle();
        expect(find.text(doubleTapLabel), findsOneWidget);
      });
    });

    group('shared', () {
      const sharedLabel = 'shared content';

      Widget buildShared({ContextualRevealPresentation? presentation}) =>
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: presentation == null
                    ? ContextualReveal.shared(
                        content: Text(sharedLabel),
                        child: Text(anchorLabel),
                      )
                    : ContextualReveal.shared(
                        content: Text(sharedLabel),
                        doubleTapPresentation: presentation,
                        child: Text(anchorLabel),
                      ),
              ),
            ),
          );

      testWidgets('reveals the same content for a tap', (tester) async {
        await tester.pumpWidget(buildShared());

        await tapAnchor(tester);

        expect(find.text(sharedLabel), findsOneWidget);
      });

      testWidgets('reveals the same content for a long press', (
        tester,
      ) async {
        await tester.pumpWidget(buildShared());

        final gesture = await pressAnchor(tester);
        expect(find.text(sharedLabel), findsOneWidget);

        await gesture.up();
        await tester.pumpAndSettle();
        expect(find.text(sharedLabel), findsNothing);
      });

      testWidgets('reveals the same content in a dialog for a double tap', (
        tester,
      ) async {
        await tester.pumpWidget(buildShared());

        await doubleTapAnchor(tester);

        expect(find.text(sharedLabel), findsOneWidget);
        expect(closeControl, findsOneWidget);
        expect(find.byType(BottomSheet), findsNothing);
      });

      testWidgets('honours the presentation it is given', (tester) async {
        await tester.pumpWidget(buildShared(presentation: .bottomSheet));

        await doubleTapAnchor(tester);

        expect(find.byType(BottomSheet), findsOneWidget);
        expect(find.text(sharedLabel), findsOneWidget);
      });
    });

    group('dispose', () {
      testWidgets('removes a popover that is on screen', (tester) async {
        await tester.pumpWidget(buildHost());
        await tapAnchor(tester);
        expect(find.text(tapLabel), findsOneWidget);

        // Replacing the tree disposes the state while the popover is up
        // and the tap's dismiss timer is pending. A timer left running
        // would fail the test when it ends.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();

        expect(find.text(tapLabel), findsNothing);
      });
    });
  });
}
