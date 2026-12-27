// packages/contextual_reveal/test/helpers/reveal_harness.dart
import 'package:contextual_reveal/contextual_reveal.dart'
    show ContextualReveal, ContextualRevealPresentation, ContextualRevealTheme;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The text of the anchor every test gestures on.
const anchorLabel = 'anchor';

/// The text of the content revealed by a tap.
const tapLabel = 'tap content';

/// The text of the content revealed by a long press.
const longPressLabel = 'long press content';

/// The text of the content revealed by a double tap.
const doubleTapLabel = 'double tap content';

/// Long enough for a lone tap to stop being a possible double tap.
///
/// The framework waits 300 ms for a second tap before it reports the
/// first one.
const tapSettleTime = Duration(milliseconds: 350);

/// The pause between the two taps of a double tap.
const betweenTaps = Duration(milliseconds: 100);

/// Long enough for a held pointer to become a long press.
///
/// The framework reports a long press after 500 ms.
const longPressHoldTime = Duration(milliseconds: 600);

/// Finds the anchor.
Finder get anchor => find.text(anchorLabel);

/// Finds the close control of dismissible content.
Finder get closeControl => find.byIcon(Icons.close);

/// Builds an app whose home shows one [ContextualReveal].
///
/// The reveal sits at [alignment] in the body of a [Scaffold]. [theme],
/// when given, is registered as an extension of a [ThemeData] of the
/// given [brightness]. [tapContent] replaces the default tap content.
/// [overlayInsets] holds the app's [Navigator], and so its [Overlay], away
/// from the edges of the window.
Widget buildHost({
  ContextualRevealPresentation presentation = .dialog,
  ContextualRevealTheme? theme,
  Brightness brightness = .light,
  Alignment alignment = Alignment.center,
  Widget? tapContent,
  EdgeInsets overlayInsets = EdgeInsets.zero,
}) => MaterialApp(
  builder: (_, navigator) => Padding(
    padding: overlayInsets,
    child: navigator,
  ),
  theme: ThemeData(brightness: brightness, extensions: [?theme]),
  home: Scaffold(
    body: Align(
      alignment: alignment,
      child: ContextualReveal(
        tapContent: tapContent ?? const Text(tapLabel),
        longPressContent: const Text(longPressLabel),
        doubleTapContent: const Text(doubleTapLabel),
        doubleTapPresentation: presentation,
        child: const Text(anchorLabel),
      ),
    ),
  ),
);

/// Taps the anchor and waits until the tap is reported and the popover
/// is placed.
///
/// The tap is reported 300 ms into the wait, so 50 ms of the tap dwell
/// has passed when this returns.
Future<void> tapAnchor(WidgetTester tester) async {
  await tester.tap(anchor);
  await tester.pump(tapSettleTime);
  await tester.pump();
}

/// Presses the anchor until the long press is reported and the popover
/// is placed.
///
/// Returns the gesture, still down, so the caller can release it.
Future<TestGesture> pressAnchor(WidgetTester tester) async {
  final gesture = await tester.startGesture(tester.getCenter(anchor));
  await tester.pump(longPressHoldTime);
  await tester.pump();
  return gesture;
}

/// Double-taps the anchor and waits for the presentation to settle.
Future<void> doubleTapAnchor(WidgetTester tester) async {
  await tester.tap(anchor);
  await tester.pump(betweenTaps);
  await tester.tap(anchor);
  await tester.pumpAndSettle();
}

/// The colour of the nearest [Material] around the text [label].
///
/// For content shown in the popover, that is the popover's surface.
Color? surfaceColorAround(WidgetTester tester, String label) {
  final surface = find.ancestor(
    of: find.text(label),
    matching: find.byType(Material),
  );
  return tester.widget<Material>(surface.first).color;
}

/// Expects [actual] to hold the same value as [expected] in every
/// property.
void expectSameValues(
  ContextualRevealTheme actual,
  ContextualRevealTheme expected,
) {
  expect(actual.barrierColor, expected.barrierColor);
  expect(actual.surfaceColor, expected.surfaceColor);
  expect(actual.popoverGap, expected.popoverGap);
  expect(actual.fadeInDuration, expected.fadeInDuration);
  expect(actual.fadeOutDuration, expected.fadeOutDuration);
  expect(actual.tapDwellDuration, expected.tapDwellDuration);
  expect(actual.pageBackButton, same(expected.pageBackButton));
}
