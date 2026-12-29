// packages/duration_display/test/src/theme/duration_display_theme_test.dart

import 'package:duration_display/duration_display.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/pump_look.dart';

void main() {
  final light = DurationDisplayTheme.from(ThemeData.light());
  final dark = DurationDisplayTheme.from(ThemeData.dark());

  Color boardColor(WidgetTester tester) {
    final box = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(DurationBoard),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    return (box.decoration as BoxDecoration).color!;
  }

  testWidgets('comes from the app theme by default', (tester) async {
    final theme = ThemeData.light();
    await pumpLook(tester, const DurationBoard(value: sample), theme: theme);
    expect(boardColor(tester), theme.colorScheme.inverseSurface);
  });

  testWidgets('can be replaced through the app theme', (tester) async {
    const teal = Color(0xFF004D40);
    final theme = ThemeData.light().copyWith(
      extensions: [light.copyWith(boardColor: teal)],
    );
    await pumpLook(tester, const DurationBoard(value: sample), theme: theme);
    expect(boardColor(tester), teal);
  });

  test('works without any text styles', () {
    final theme = ThemeData.light().copyWith(textTheme: const TextTheme());
    expect(
      DurationDisplayTheme.from(theme).numberStyle.fontWeight,
      FontWeight.w500,
    );
  });

  test('copyWith keeps what is not given', () {
    final copy = light.copyWith(spacing: 3);
    expect(copy.spacing, 3);
    expect(copy.numberStyle, light.numberStyle);
    expect(copy.ringTrackColor, light.ringTrackColor);
  });

  test('lerp runs from one theme to the other', () {
    final wide = dark.copyWith(spacing: 48);
    expect(light.lerp(null, 0.5), light);
    expect(light.lerp(wide, 0).boardColor, light.boardColor);
    expect(light.lerp(wide, 0.5).spacing, 36);
    expect(light.lerp(wide, 1).boardColor, wide.boardColor);
    expect(
      light.lerp(wide, 1).ringNumberStyle.color,
      wide.ringNumberStyle.color,
    );
  });
}
