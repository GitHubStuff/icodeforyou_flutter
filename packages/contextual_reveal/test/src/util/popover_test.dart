// packages/contextual_reveal/test/src/util/popover_test.dart
//
// The popover is private to the library, so it is tested through
// ContextualReveal.
// ignore_for_file: prefer_const_constructors
import 'package:contextual_reveal/contextual_reveal.dart'
    show ContextualRevealTheme;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/reveal_harness.dart';

void main() {
  const red = Color(0xFFFF0000);
  const blue = Color(0xFF0000FF);
  final defaults = ContextualRevealTheme.light();

  group('popover', () {
    group('placement', () {
      testWidgets('sits above the anchor when it fits there', (tester) async {
        await tester.pumpWidget(buildHost());

        await tapAnchor(tester);

        final anchorRect = tester.getRect(anchor);
        final contentRect = tester.getRect(find.text(tapLabel));
        expect(
          contentRect.bottom,
          moreOrLessEquals(anchorRect.top - defaults.popoverGap),
        );
        expect(contentRect.left, moreOrLessEquals(anchorRect.left));
      });

      testWidgets('sits below the anchor when it does not fit above', (
        tester,
      ) async {
        await tester.pumpWidget(buildHost(alignment: Alignment.topCenter));

        await tapAnchor(tester);

        final anchorRect = tester.getRect(anchor);
        final contentRect = tester.getRect(find.text(tapLabel));
        expect(
          contentRect.top,
          moreOrLessEquals(anchorRect.bottom + defaults.popoverGap),
        );
        expect(contentRect.left, moreOrLessEquals(anchorRect.left));
      });

      testWidgets('keeps the gap the theme asks for', (tester) async {
        const gap = 20.0;
        await tester.pumpWidget(
          buildHost(
            alignment: Alignment.topCenter,
            theme: defaults.copyWith(popoverGap: gap),
          ),
        );

        await tapAnchor(tester);

        expect(
          tester.getRect(find.text(tapLabel)).top,
          moreOrLessEquals(tester.getRect(anchor).bottom + gap),
        );
      });

      testWidgets('is pulled back to stay inside the screen', (tester) async {
        const contentKey = Key('wide content');
        const contentWidth = 300.0;
        await tester.pumpWidget(
          buildHost(
            alignment: Alignment.centerRight,
            tapContent: SizedBox(
              key: contentKey,
              width: contentWidth,
              height: 20,
            ),
          ),
        );

        await tapAnchor(tester);

        final screenWidth = tester.getSize(find.byType(MaterialApp)).width;
        final anchorRect = tester.getRect(anchor);
        final contentRect = tester.getRect(find.byKey(contentKey));
        expect(anchorRect.left + contentWidth, greaterThan(screenWidth));
        expect(contentRect.right, moreOrLessEquals(screenWidth));
        expect(contentRect.width, moreOrLessEquals(contentWidth));
      });

      testWidgets('starts at the left edge when wider than the screen', (
        tester,
      ) async {
        const contentKey = Key('oversized content');
        await tester.pumpWidget(
          buildHost(
            tapContent: SizedBox(key: contentKey, width: 5000, height: 20),
          ),
        );

        await tapAnchor(tester);

        expect(tester.getRect(find.byKey(contentKey)).left, 0);
      });
    });

    group('placement in an overlay smaller than the window', () {
      const overlayInsets = EdgeInsets.only(left: 200, top: 100, right: 50);

      testWidgets('sits above the anchor when it fits there', (tester) async {
        await tester.pumpWidget(buildHost(overlayInsets: overlayInsets));

        await tapAnchor(tester);

        final anchorRect = tester.getRect(anchor);
        final contentRect = tester.getRect(find.text(tapLabel));
        expect(
          contentRect.bottom,
          moreOrLessEquals(anchorRect.top - defaults.popoverGap),
        );
        expect(contentRect.left, moreOrLessEquals(anchorRect.left));
      });

      testWidgets('sits below an anchor at the top of the overlay', (
        tester,
      ) async {
        await tester.pumpWidget(
          buildHost(
            alignment: Alignment.topCenter,
            overlayInsets: overlayInsets,
          ),
        );

        await tapAnchor(tester);

        final anchorRect = tester.getRect(anchor);
        final contentRect = tester.getRect(find.text(tapLabel));
        expect(
          contentRect.top,
          moreOrLessEquals(anchorRect.bottom + defaults.popoverGap),
        );
        expect(contentRect.left, moreOrLessEquals(anchorRect.left));
      });

      testWidgets('is pulled back to stay inside the overlay', (tester) async {
        const contentKey = Key('wide content');
        await tester.pumpWidget(
          buildHost(
            alignment: Alignment.centerRight,
            tapContent: SizedBox(key: contentKey, width: 300, height: 20),
            overlayInsets: overlayInsets,
          ),
        );

        await tapAnchor(tester);

        final overlayRect = tester.getRect(find.byType(Navigator));
        final contentRect = tester.getRect(find.byKey(contentKey));
        expect(contentRect.right, moreOrLessEquals(overlayRect.right));
      });
    });

    group('passive mode', () {
      testWidgets('leaves the content on screen when it is tapped', (
        tester,
      ) async {
        await tester.pumpWidget(buildHost());
        await tapAnchor(tester);

        await tester.tap(find.text(tapLabel));
        await tester.pump();

        expect(find.text(tapLabel), findsOneWidget);
      });

      testWidgets('leaves the content on screen for a tap elsewhere', (
        tester,
      ) async {
        await tester.pumpWidget(buildHost());
        await tapAnchor(tester);

        await tester.tapAt(const Offset(5, 5));
        await tester.pump();

        expect(find.text(tapLabel), findsOneWidget);
      });
    });

    group('interactive mode', () {
      testWidgets('dismisses the content for a tap on the barrier', (
        tester,
      ) async {
        await tester.pumpWidget(buildHost(presentation: .popover));
        await doubleTapAnchor(tester);

        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();

        expect(find.text(doubleTapLabel), findsNothing);
      });

      testWidgets('keeps the content for a tap on the content', (
        tester,
      ) async {
        await tester.pumpWidget(buildHost(presentation: .popover));
        await doubleTapAnchor(tester);

        await tester.tap(find.text(doubleTapLabel));
        await tester.pumpAndSettle();

        expect(find.text(doubleTapLabel), findsOneWidget);
      });
    });

    group('theme', () {
      testWidgets('paints the surface in the theme surface colour', (
        tester,
      ) async {
        await tester.pumpWidget(
          buildHost(theme: defaults.copyWith(surfaceColor: red)),
        );

        await tapAnchor(tester);

        expect(surfaceColorAround(tester, tapLabel), red);
      });

      testWidgets('restyles a popover that is on screen', (tester) async {
        await tester.pumpWidget(
          buildHost(
            presentation: .popover,
            theme: defaults.copyWith(surfaceColor: red),
          ),
        );
        await doubleTapAnchor(tester);
        expect(surfaceColorAround(tester, doubleTapLabel), red);

        await tester.pumpWidget(
          buildHost(
            presentation: .popover,
            theme: defaults.copyWith(surfaceColor: blue),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(doubleTapLabel), findsOneWidget);
        expect(surfaceColorAround(tester, doubleTapLabel), blue);
      });

      testWidgets('restyles a hidden popover for its next use', (
        tester,
      ) async {
        await tester.pumpWidget(
          buildHost(theme: defaults.copyWith(surfaceColor: red)),
        );
        await tester.pumpWidget(
          buildHost(theme: defaults.copyWith(surfaceColor: blue)),
        );
        await tester.pumpAndSettle();

        await tapAnchor(tester);

        expect(surfaceColorAround(tester, tapLabel), blue);
      });
    });
  });
}
