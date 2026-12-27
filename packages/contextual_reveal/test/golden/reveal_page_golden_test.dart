// packages/contextual_reveal/test/golden/reveal_page_golden_test.dart
//
// The reveal page is private to the library, so its goldens are taken
// through ContextualReveal.
import 'package:contextual_reveal/contextual_reveal.dart'
    show ContextualRevealTheme;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/golden_harness.dart';
import '../helpers/reveal_harness.dart';

void main() {
  testWidgets(
    'reveal page renders with the platform back button',
    tags: golden,
    (tester) async {
      await useGoldenSurface(tester);
      await tester.pumpWidget(buildHost(presentation: .page));

      await doubleTapAnchor(tester);

      await expectGolden('reveal_page_default_back_button');
    },
  );

  testWidgets(
    'reveal page renders with the theme back button',
    tags: golden,
    (tester) async {
      await useGoldenSurface(tester);
      await tester.pumpWidget(
        buildHost(
          presentation: .page,
          theme: const ContextualRevealTheme.light().copyWith(
            pageBackButton: const Icon(Icons.arrow_downward),
          ),
        ),
      );

      await doubleTapAnchor(tester);

      await expectGolden('reveal_page_theme_back_button');
    },
  );
}
