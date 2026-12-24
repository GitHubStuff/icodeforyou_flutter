// packages/slide_indexed_stack/test/golden/slide_indexed_stack_test.dart
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slide_indexed_stack/slide_indexed_stack.dart'
    show SlideIndexedStack;

/// Tag that keeps these tests out of the coverage run.
const List<String> _kGoldenTags = <String>['golden'];

/// The viewport every golden is captured at, in logical pixels.
const Size _kViewport = Size(400, 300);

/// How long each slide runs. Passed explicitly so the goldens do not
/// depend on the widget's default.
const Duration _kSlideDuration = Duration(milliseconds: 400);

/// Half of [_kSlideDuration]: the instant both sliding children share
/// the viewport equally.
const Duration _kHalfSlide = Duration(milliseconds: 200);

/// One solid color per child. Solid colors keep the goldens independent
/// of font rendering, so they are stable across platforms.
const List<Color> _kChildColors = <Color>[
  Color(0xFFD32F2F),
  Color(0xFF388E3C),
  Color(0xFF1976D2),
];

void main() {
  testWidgets(
    'SlideIndexedStack at rest shows only the selected child',
    tags: _kGoldenTags,
    (tester) async {
      _sizeView(tester);

      await tester.pumpWidget(const _Subject(index: 0));

      await _expectGolden('at_rest');
    },
  );

  testWidgets(
    'SlideIndexedStack halfway through a forward slide',
    tags: _kGoldenTags,
    (tester) async {
      _sizeView(tester);

      await tester.pumpWidget(const _Subject(index: 0));
      await _slideHalfwayTo(tester, index: 1);

      await _expectGolden('forward_mid_slide');
    },
  );

  testWidgets(
    'SlideIndexedStack halfway through a backward slide',
    tags: _kGoldenTags,
    (tester) async {
      _sizeView(tester);

      await tester.pumpWidget(const _Subject(index: 2));
      await _slideHalfwayTo(tester, index: 1);

      await _expectGolden('backward_mid_slide');
    },
  );

  testWidgets(
    'SlideIndexedStack settled after a slide shows only the new child',
    tags: _kGoldenTags,
    (tester) async {
      _sizeView(tester);

      await tester.pumpWidget(const _Subject(index: 0));
      await tester.pumpWidget(const _Subject(index: 1));
      await tester.pumpAndSettle();

      await _expectGolden('settled');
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

/// Switches the stack to [index] and stops halfway through the slide.
Future<void> _slideHalfwayTo(
  WidgetTester tester, {
  required int index,
}) async {
  await tester.pumpWidget(_Subject(index: index));
  // The first frame after the index change only starts the ticker; the
  // slide's clock begins counting from it.
  await tester.pump();
  await tester.pump(_kHalfSlide);
}

/// Compares the stack against `goldens/slide_indexed_stack_<name>.png`.
Future<void> _expectGolden(String name) {
  return expectLater(
    find.byType(SlideIndexedStack),
    matchesGoldenFile('goldens/slide_indexed_stack_$name.png'),
  );
}

/// The widget under test, with only the ancestors it needs.
///
/// [Directionality] is required by the [Stack] inside the widget.
/// [RepaintBoundary] makes the captured image exactly the
/// [SlideIndexedStack] and nothing else.
class _Subject extends StatelessWidget {
  const _Subject({required this.index});

  /// The child the stack should show.
  final int index;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        child: SlideIndexedStack(
          index: index,
          duration: _kSlideDuration,
          curve: Curves.linear,
          children: <Widget>[
            for (final color in _kChildColors)
              SizedBox.expand(child: ColoredBox(color: color)),
          ],
        ),
      ),
    );
  }
}
