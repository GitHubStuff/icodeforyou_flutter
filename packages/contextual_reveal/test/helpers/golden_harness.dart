// packages/contextual_reveal/test/helpers/golden_harness.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Tag that keeps golden tests out of the coverage run.
const golden = ['golden'];

/// The logical size every golden is rendered at.
const goldenSurfaceSize = Size(800, 600);

/// Long enough for the popover's default fade-in to finish.
///
/// A golden taken sooner would capture the popover partly transparent.
const fadeInSettleTime = Duration(milliseconds: 300);

/// Fixes the surface at [goldenSurfaceSize] for the current test, so a
/// golden renders the same on every platform.
///
/// The size is restored when the test ends.
Future<void> useGoldenSurface(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(goldenSurfaceSize);
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

/// Compares the whole app with the golden file `goldens/<name>.png`.
///
/// The whole app is captured, not the `ContextualReveal` alone, because
/// revealed content is drawn in the overlay or on another route and so
/// lies outside the widget's own bounds.
Future<void> expectGolden(String name) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('goldens/$name.png'),
);
