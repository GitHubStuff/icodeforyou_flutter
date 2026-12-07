// packages/animated_checkbox/test/golden/animated_checkbox_test.dart
import 'package:animated_checkbox/animated_checkbox.dart' show AnimatedCheckbox;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tag that keeps these tests out of the coverage run.
const List<String> _kGoldenTags = <String>['golden'];

/// The viewport every golden is captured in, in logical pixels.
const Size _kViewport = Size(200, 200);

/// How long each animation runs. Passed explicitly so the goldens do not
/// depend on the widget's default.
const Duration _kDuration = Duration(milliseconds: 400);

/// Half of [_kDuration]: with a linear curve, exactly half of the
/// checkmark's length has been drawn.
const Duration _kHalfDuration = Duration(milliseconds: 200);

/// An opaque background, so a fully dissolved checkbox is a visible
/// square rather than a transparent image.
const Color _kBackground = Color(0xFFFFFFFF);

/// The checkmark stroke color.
const Color _kStroke = Color(0xFF1976D2);

void main() {
  testWidgets(
    'AnimatedCheckbox halfway through drawing the checkmark',
    tags: _kGoldenTags,
    (tester) async {
      _sizeView(tester);

      await tester.pumpWidget(const _Subject(draw: true));
      // Guarantees the animation's clock has started before advancing it.
      await tester.pump();
      await tester.pump(_kHalfDuration);

      await _expectGolden('draw_halfway');
    },
  );

  testWidgets(
    'AnimatedCheckbox with the checkmark fully drawn',
    tags: _kGoldenTags,
    (tester) async {
      _sizeView(tester);

      await tester.pumpWidget(const _Subject(draw: true));
      await tester.pumpAndSettle();

      await _expectGolden('draw_settled');
    },
  );

  testWidgets(
    'AnimatedCheckbox on the first frame of the dissolve',
    tags: _kGoldenTags,
    (tester) async {
      _sizeView(tester);

      await tester.pumpWidget(const _Subject(draw: true));
      await tester.pumpAndSettle();
      // The frame that flips `draw` paints the dissolve at progress zero:
      // every particle still sits on the checkmark path, before any
      // random velocity or stagger has had an effect.
      await tester.pumpWidget(const _Subject(draw: false));

      await _expectGolden('dissolve_start');

      // Let the animation finish so no ticker outlives the test.
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'AnimatedCheckbox fully dissolved shows only its background',
    tags: _kGoldenTags,
    (tester) async {
      _sizeView(tester);

      await tester.pumpWidget(const _Subject(draw: true));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const _Subject(draw: false));
      await tester.pumpAndSettle();

      await _expectGolden('dissolve_settled');
    },
  );
}

/// Sizes the test view to [_kViewport] at a 1:1 pixel ratio and restores
/// it when the test ends.
void _sizeView(WidgetTester tester) {
  tester.view.physicalSize = _kViewport;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Compares the checkbox against `goldens/animated_checkbox_<name>.png`.
Future<void> _expectGolden(String name) {
  return expectLater(
    find.byType(AnimatedCheckbox),
    matchesGoldenFile('goldens/animated_checkbox_$name.png'),
  );
}

/// Satisfies the required completion callback; the goldens do not use it.
void _ignoreCompletion(bool _) {}

/// The widget under test, with only the ancestors it needs.
///
/// [Center] gives the checkbox loose constraints, so it keeps its own
/// 100 by 100 size instead of being stretched to the viewport.
/// [RepaintBoundary] makes the captured image exactly the
/// [AnimatedCheckbox] and nothing else.
class _Subject extends StatelessWidget {
  const _Subject({required this.draw});

  /// Whether the checkmark draws in (`true`) or dissolves out (`false`).
  final bool draw;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: RepaintBoundary(
        child: AnimatedCheckbox(
          draw: draw,
          onAnimationComplete: _ignoreCompletion,
          background: _kBackground,
          strokeColor: _kStroke,
          duration: _kDuration,
          curve: Curves.linear,
        ),
      ),
    );
  }
}
