// packages/contextual_reveal/test/golden/dismissible_content_golden_test.dart
//
// The dismissible content widget is private to the library, so its
// goldens are taken through ContextualReveal, once for each surface that
// uses it.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/golden_harness.dart';
import '../helpers/reveal_harness.dart';

void main() {
  testWidgets(
    'dismissible content renders in an interactive popover',
    tags: golden,
    (tester) async {
      await useGoldenSurface(tester);
      await tester.pumpWidget(buildHost(presentation: .popover));

      await doubleTapAnchor(tester);

      await expectGolden('dismissible_content_popover');
    },
  );

  testWidgets(
    'dismissible content renders in a dialog over the light barrier',
    tags: golden,
    (tester) async {
      await useGoldenSurface(tester);
      await tester.pumpWidget(buildHost());

      await doubleTapAnchor(tester);

      await expectGolden('dismissible_content_dialog_light');
    },
  );

  testWidgets(
    'dismissible content renders in a dialog over the dark barrier',
    tags: golden,
    (tester) async {
      await useGoldenSurface(tester);
      await tester.pumpWidget(buildHost(brightness: .dark));

      await doubleTapAnchor(tester);

      await expectGolden('dismissible_content_dialog_dark');
    },
  );

  testWidgets(
    'dismissible content renders in a bottom sheet',
    tags: golden,
    (tester) async {
      await useGoldenSurface(tester);
      await tester.pumpWidget(buildHost(presentation: .bottomSheet));

      await doubleTapAnchor(tester);

      await expectGolden('dismissible_content_bottom_sheet');
    },
  );
}
