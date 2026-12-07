// packages/uninherited_text/test/golden/uninherited_text_golden_test.dart
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uninherited_text/uninherited_text.dart' show UninheritedText;

/// Tag that keeps these tests out of the coverage run.
const List<String> _kGoldenTags = <String>['golden'];

/// The viewport every golden is captured at, in logical pixels.
const Size _kViewport = Size(400, 300);

/// The message shown in every golden.
const String _kMessage = 'Startup failed';

/// Background used by the custom-appearance golden.
const Color _kCustomBackground = Color(0xFFFFFFFF);

/// Text style used by the custom-appearance golden.
const TextStyle _kCustomStyle = TextStyle(
  color: Color(0xFF1976D2),
  fontSize: 20,
  decoration: TextDecoration.none,
  fontWeight: FontWeight.w400,
);

void main() {
  testWidgets(
    'UninheritedText with default appearance, mounted as the root widget',
    tags: _kGoldenTags,
    (tester) async {
      _sizeView(tester);

      await tester.pumpWidget(
        const RepaintBoundary(child: UninheritedText(_kMessage)),
      );

      await _expectGolden('default');
    },
  );

  testWidgets(
    'UninheritedText with a custom background and style',
    tags: _kGoldenTags,
    (tester) async {
      _sizeView(tester);

      await tester.pumpWidget(
        const RepaintBoundary(
          child: UninheritedText(
            _kMessage,
            backgroundColor: _kCustomBackground,
            style: _kCustomStyle,
          ),
        ),
      );

      await _expectGolden('custom');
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

/// Compares the widget against `goldens/uninherited_text_<name>.png`.
Future<void> _expectGolden(String name) {
  return expectLater(
    find.byType(UninheritedText),
    matchesGoldenFile('goldens/uninherited_text_$name.png'),
  );
}
