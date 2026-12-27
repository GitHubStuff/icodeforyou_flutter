// packages/ext_color/test/golden/color_pair_golden_test.dart
import 'package:ext_color/ext_color.dart' show ColorPair;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The pair under test. The two colors differ clearly, so a golden that
/// picked the wrong side is obvious at a glance.
const ColorPair _pair = ColorPair(
  dark: Color(0xFF1976D2),
  light: Color(0xFFFFA000),
);

/// The surface every golden is captured at, in logical pixels.
const Size _surface = Size(200, 200);

void main() {
  /// Tag that keeps these tests out of the coverage run.
  const golden = ['golden'];

  testWidgets(
    'ColorPair renders its light color under a light theme',
    tags: golden,
    (tester) async {
      await _expectGolden(tester, Brightness.light, 'light');
    },
  );

  testWidgets(
    'ColorPair renders its dark color under a dark theme',
    tags: golden,
    (tester) async {
      await _expectGolden(tester, Brightness.dark, 'dark');
    },
  );
}

/// Pumps a [_Swatch] themed with [brightness] and compares it against
/// `goldens/color_pair_<name>.png`.
Future<void> _expectGolden(
  WidgetTester tester,
  Brightness brightness,
  String name,
) async {
  // 1. Set explicit surface size for consistent rendering across platforms
  await tester.binding.setSurfaceSize(_surface);
  addTearDown(() => tester.binding.setSurfaceSize(null));

  // 2. Pump the swatch
  await tester.pumpWidget(_Swatch(brightness: brightness));

  // 3. Compare golden file
  await expectLater(
    find.byType(_Swatch),
    matchesGoldenFile('goldens/color_pair_$name.png'),
  );
}

/// A solid swatch filled with whatever [_pair] resolves to under a
/// [Theme] of the given [brightness].
///
/// A solid color keeps the golden independent of font rendering.
/// [RepaintBoundary] makes the captured image exactly the swatch.
class _Swatch extends StatelessWidget {
  const _Swatch({required this.brightness});

  /// The theme brightness the pair resolves against.
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Theme(
        data: ThemeData(brightness: brightness),
        // The Builder supplies a context below the Theme for
        // `ColorPair.current` to read.
        child: Builder(
          builder: (context) => SizedBox.expand(
            child: ColoredBox(color: _pair.current(context)),
          ),
        ),
      ),
    );
  }
}
