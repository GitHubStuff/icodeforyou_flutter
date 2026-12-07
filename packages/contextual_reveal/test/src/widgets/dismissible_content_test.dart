// packages/contextual_reveal/test/src/widgets/dismissible_content_test.dart
//
// The dismissible content widget is private to the library, so it is
// tested through ContextualReveal.
import 'package:contextual_reveal/contextual_reveal.dart'
    show ContextualRevealPresentation;
import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/reveal_harness.dart'
    show
        buildHost,
        closeControl,
        doubleTapAnchor,
        doubleTapLabel,
        longPressLabel,
        pressAnchor,
        tapAnchor,
        tapLabel;

void main() {
  group('dismissible content', () {
    for (final presentation in [
      ContextualRevealPresentation.popover,
      ContextualRevealPresentation.dialog,
      ContextualRevealPresentation.bottomSheet,
    ]) {
      group('presented as ${presentation.name}', () {
        testWidgets('shows one close control above the content', (
          tester,
        ) async {
          await tester.pumpWidget(buildHost(presentation: presentation));

          await doubleTapAnchor(tester);

          expect(closeControl, findsOneWidget);
          final controlRect = tester.getRect(closeControl);
          final contentRect = tester.getRect(find.text(doubleTapLabel));
          expect(
            controlRect.bottom,
            lessThanOrEqualTo(contentRect.top + precisionErrorTolerance),
          );
        });

        testWidgets('dismisses the content when the control is tapped', (
          tester,
        ) async {
          await tester.pumpWidget(buildHost(presentation: presentation));
          await doubleTapAnchor(tester);

          await tester.tap(closeControl);
          await tester.pumpAndSettle();

          expect(find.text(doubleTapLabel), findsNothing);
          expect(closeControl, findsNothing);
        });
      });
    }

    testWidgets('puts the close control at the trailing edge', (
      tester,
    ) async {
      await tester.pumpWidget(buildHost());

      await doubleTapAnchor(tester);

      expect(
        tester.getRect(closeControl).right,
        moreOrLessEquals(tester.getRect(find.text(doubleTapLabel)).right),
      );
    });

    testWidgets('is not used for content presented as a page', (
      tester,
    ) async {
      await tester.pumpWidget(buildHost(presentation: .page));

      await doubleTapAnchor(tester);

      expect(find.text(doubleTapLabel), findsOneWidget);
      expect(closeControl, findsNothing);
    });

    testWidgets('is not used for tap content', (tester) async {
      await tester.pumpWidget(buildHost());

      await tapAnchor(tester);

      expect(find.text(tapLabel), findsOneWidget);
      expect(closeControl, findsNothing);
    });

    testWidgets('is not used for long-press content', (tester) async {
      await tester.pumpWidget(buildHost());

      final gesture = await pressAnchor(tester);

      expect(find.text(longPressLabel), findsOneWidget);
      expect(closeControl, findsNothing);

      await gesture.up();
      await tester.pumpAndSettle();
    });
  });
}
