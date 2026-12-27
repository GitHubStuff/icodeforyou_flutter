// packages/contextual_reveal/test/golden/contextual_reveal_golden_test.dart
import 'package:contextual_reveal/contextual_reveal.dart'
    show ContextualRevealTheme;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/golden_harness.dart';
import '../helpers/reveal_harness.dart';

void main() {
  testWidgets(
    'ContextualReveal renders only its child before any gesture',
    tags: golden,
    (tester) async {
      await useGoldenSurface(tester);
      await tester.pumpWidget(buildHost());

      await expectGolden('contextual_reveal_idle');
    },
  );

  testWidgets(
    'ContextualReveal renders tap content above its child',
    tags: golden,
    (tester) async {
      await useGoldenSurface(tester);
      await tester.pumpWidget(buildHost());

      await tapAnchor(tester);
      await tester.pump(fadeInSettleTime);

      await expectGolden('contextual_reveal_tap');

      // Let the dwell run out so the test ends with nothing on screen.
      await tester.pump(const ContextualRevealTheme.light().tapDwellDuration);
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'ContextualReveal renders tap content below a child at the top edge',
    tags: golden,
    (tester) async {
      await useGoldenSurface(tester);
      await tester.pumpWidget(buildHost(alignment: Alignment.topCenter));

      await tapAnchor(tester);
      await tester.pump(fadeInSettleTime);

      await expectGolden('contextual_reveal_tap_below');

      await tester.pump(const ContextualRevealTheme.light().tapDwellDuration);
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'ContextualReveal renders long-press content while the press is held',
    tags: golden,
    (tester) async {
      await useGoldenSurface(tester);
      await tester.pumpWidget(buildHost());

      final gesture = await pressAnchor(tester);
      await tester.pump(fadeInSettleTime);

      await expectGolden('contextual_reveal_long_press');

      await gesture.up();
      await tester.pumpAndSettle();
    },
  );
}
