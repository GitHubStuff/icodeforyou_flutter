// packages/contextual_reveal/test/src/widgets/reveal_page_test.dart
//
// The reveal page is private to the library, so it is tested through
// ContextualReveal.
// ignore_for_file: prefer_const_constructors
import 'package:contextual_reveal/contextual_reveal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/reveal_harness.dart';

void main() {
  group('reveal page', () {
    testWidgets('hosts the content in the body of a scaffold', (
      tester,
    ) async {
      await tester.pumpWidget(buildHost(presentation: .page));

      await doubleTapAnchor(tester);

      expect(
        find.descendant(
          of: find.byType(SafeArea),
          matching: find.text(doubleTapLabel),
        ),
        findsOneWidget,
      );
      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('shows the platform back button by default', (tester) async {
      await tester.pumpWidget(buildHost(presentation: .page));

      await doubleTapAnchor(tester);

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(BackButton),
        ),
        findsOneWidget,
      );
    });

    testWidgets('returns to the anchor when the back button is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(buildHost(presentation: .page));
      await doubleTapAnchor(tester);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text(doubleTapLabel), findsNothing);
      expect(anchor, findsOneWidget);
    });

    testWidgets('shows the theme back button in place of the default', (
      tester,
    ) async {
      const backButtonKey = Key('custom back button');
      await tester.pumpWidget(
        buildHost(
          presentation: .page,
          theme: ContextualRevealTheme.light().copyWith(
            pageBackButton: Icon(Icons.arrow_downward, key: backButtonKey),
          ),
        ),
      );

      await doubleTapAnchor(tester);

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byKey(backButtonKey),
        ),
        findsOneWidget,
      );
      expect(find.byType(BackButton), findsNothing);
    });
  });
}
