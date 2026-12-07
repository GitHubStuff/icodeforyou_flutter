// packages/length_colored_border_field/test/golden/length_colored_border_field_golden_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:length_colored_border_field/src/color_point.dart'
    show ColorPoint;
import 'package:length_colored_border_field/src/color_point_ramp.dart'
    show ColorPointRamp;
import 'package:length_colored_border_field/src/length_colored_border_field.dart'
    show LengthColoredBorderField;

const _red = Color(0xFFFF0000);
const _blue = Color(0xFF0000FF);

/// red for length < 3, blue for length >= 3.
ColorPointRamp _redBlueRamp() => ColorPointRamp(const [
  ColorPoint(point: 0, color: _red),
  ColorPoint(point: 3, color: _blue),
]);

/// Pads the field so the counter pill, which overhangs the top edge of the
/// border, is not clipped by the surface.
Widget _app(Widget child) => MaterialApp(
  home: Scaffold(
    body: Padding(padding: const EdgeInsets.all(24), child: child),
  ),
);

void main() {
  /// Tag that keeps these tests out of the coverage run.
  const golden = ['golden'];

  /// Explicit surface size for consistent rendering across platforms.
  Future<void> setSurface(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  testWidgets(
    'LengthColoredBorderField renders correctly without maxLength',
    tags: golden,
    (tester) async {
      await setSurface(tester);

      await tester.pumpWidget(
        _app(LengthColoredBorderField(ramp: _redBlueRamp())),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(LengthColoredBorderField),
        matchesGoldenFile('goldens/length_colored_border_field.png'),
      );
    },
  );

  testWidgets(
    'LengthColoredBorderField renders correctly with maxLength',
    tags: golden,
    (tester) async {
      await setSurface(tester);

      // Pre-filled, caller-owned controller: the field shows text without
      // taking focus, so no blinking cursor lands in the golden.
      final controller = TextEditingController(text: 'abc');
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _app(
          LengthColoredBorderField(
            ramp: _redBlueRamp(),
            controller: controller,
            maxLength: 5,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(LengthColoredBorderField),
        matchesGoldenFile(
          'goldens/length_colored_border_field_max_length.png',
        ),
      );
    },
  );
}
