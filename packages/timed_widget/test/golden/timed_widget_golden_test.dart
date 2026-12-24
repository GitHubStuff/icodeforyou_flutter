// packages/timed_widget/test/golden/timed_widget_golden_test.dart
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timed_widget/timed_widget.dart' show TimedWidget;

/// Tag that keeps these tests out of the coverage run.
const List<String> _kGoldenTags = <String>['golden'];

/// The viewport every golden is captured at, in logical pixels.
const Size _kViewport = Size(400, 300);

/// How long the timer runs. Passed explicitly so the goldens do not
/// depend on the widget's default.
const Duration _kDuration = Duration(seconds: 1);

/// The child's solid color. A solid color keeps the goldens independent
/// of font rendering, so they are stable across platforms.
const Color _kChildColor = Color(0xFF1976D2);

void main() {
  testWidgets(
    'TimedWidget paints its child while the timer runs',
    tags: _kGoldenTags,
    (tester) async {
      _sizeView(tester);

      await tester.pumpWidget(const _Subject());

      await _expectGolden('running');

      // Let the timer fire; a test must not end with a pending timer.
      await tester.pump(_kDuration);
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

/// Compares the widget against `goldens/timed_widget_<name>.png`.
Future<void> _expectGolden(String name) {
  return expectLater(
    find.byType(TimedWidget),
    matchesGoldenFile('goldens/timed_widget_$name.png'),
  );
}

/// The goldens only capture pixels; nothing reacts to the timer.
void _onFinish() {}

/// The widget under test, with only the ancestor it needs.
///
/// [RepaintBoundary] makes the captured image exactly the
/// [TimedWidget] and nothing else.
class _Subject extends StatelessWidget {
  const _Subject();

  @override
  Widget build(BuildContext context) {
    return const RepaintBoundary(
      child: TimedWidget(
        duration: _kDuration,
        onFinish: _onFinish,
        child: SizedBox.expand(child: ColoredBox(color: _kChildColor)),
      ),
    );
  }
}
