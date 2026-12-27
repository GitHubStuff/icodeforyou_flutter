// packages/contextual_reveal/test/src/contextual_reveal_theme_test.dart
//
// The theme's constructors are const. A const call is evaluated by the
// compiler and records no coverage hit, so these tests build themes at
// run time on purpose.
// ignore_for_file: prefer_const_constructors
import 'dart:ui' show lerpDouble;

import 'package:contextual_reveal/contextual_reveal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/reveal_harness.dart';

void main() {
  const customBarrier = Color(0xFF112233);
  const customSurface = Color(0xFF445566);
  const customGap = 20.0;
  const customFadeIn = Duration(milliseconds: 10);
  const customFadeOut = Duration(milliseconds: 20);
  const customDwell = Duration(milliseconds: 30);
  const customBackButton = Icon(Icons.arrow_downward);

  ContextualRevealTheme customTheme() => ContextualRevealTheme(
    barrierColor: customBarrier,
    surfaceColor: customSurface,
    popoverGap: customGap,
    fadeInDuration: customFadeIn,
    fadeOutDuration: customFadeOut,
    tapDwellDuration: customDwell,
    pageBackButton: customBackButton,
  );

  /// Pumps an app with [theme] and returns what
  /// [ContextualRevealTheme.of] resolves below it.
  Future<ContextualRevealTheme> resolveBelow(
    WidgetTester tester,
    ThemeData theme,
  ) async {
    late ContextualRevealTheme resolved;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) {
            resolved = ContextualRevealTheme.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return resolved;
  }

  group('ContextualRevealTheme', () {
    group('unnamed constructor', () {
      test('stores every value it is given', () {
        final theme = customTheme();

        expect(theme.barrierColor, customBarrier);
        expect(theme.surfaceColor, customSurface);
        expect(theme.popoverGap, customGap);
        expect(theme.fadeInDuration, customFadeIn);
        expect(theme.fadeOutDuration, customFadeOut);
        expect(theme.tapDwellDuration, customDwell);
        expect(theme.pageBackButton, same(customBackButton));
      });

      test('leaves pageBackButton null when it is omitted', () {
        final theme = ContextualRevealTheme(
          barrierColor: customBarrier,
          surfaceColor: customSurface,
          popoverGap: customGap,
          fadeInDuration: customFadeIn,
          fadeOutDuration: customFadeOut,
          tapDwellDuration: customDwell,
        );

        expect(theme.pageBackButton, isNull);
      });
    });

    group('light', () {
      test('uses the light defaults', () {
        final theme = ContextualRevealTheme.light();

        expect(theme.barrierColor, const Color.fromARGB(175, 255, 255, 255));
        expect(theme.surfaceColor, const Color(0x00000000));
        expect(theme.popoverGap, 8.0);
        expect(theme.fadeInDuration, const Duration(milliseconds: 200));
        expect(theme.fadeOutDuration, const Duration(milliseconds: 250));
        expect(theme.tapDwellDuration, const Duration(milliseconds: 750));
        expect(theme.pageBackButton, isNull);
      });
    });

    group('dark', () {
      test('uses the dark defaults', () {
        final theme = ContextualRevealTheme.dark();

        expect(theme.barrierColor, const Color.fromARGB(175, 0, 0, 0));
        expect(theme.surfaceColor, const Color(0x00000000));
        expect(theme.popoverGap, 8.0);
        expect(theme.fadeInDuration, const Duration(milliseconds: 200));
        expect(theme.fadeOutDuration, const Duration(milliseconds: 250));
        expect(theme.tapDwellDuration, const Duration(milliseconds: 750));
        expect(theme.pageBackButton, isNull);
      });

      test('differs from light only in its barrier colour', () {
        final light = ContextualRevealTheme.light();
        final dark = ContextualRevealTheme.dark();

        expect(dark.barrierColor, isNot(light.barrierColor));
        expectSameValues(dark.copyWith(barrierColor: light.barrierColor), light);
      });
    });

    group('of', () {
      testWidgets('returns the extension registered on the theme', (
        tester,
      ) async {
        final registered = customTheme();

        final resolved = await resolveBelow(
          tester,
          ThemeData(extensions: [registered]),
        );

        expect(resolved, same(registered));
      });

      testWidgets('falls back to light below a light theme', (tester) async {
        final resolved = await resolveBelow(
          tester,
          ThemeData(brightness: Brightness.light),
        );

        expect(resolved, same(const ContextualRevealTheme.light()));
      });

      testWidgets('falls back to dark below a dark theme', (tester) async {
        final resolved = await resolveBelow(
          tester,
          ThemeData(brightness: Brightness.dark),
        );

        expect(resolved, same(const ContextualRevealTheme.dark()));
      });
    });

    group('copyWith', () {
      test('keeps every value when called without arguments', () {
        final theme = customTheme();

        final copy = theme.copyWith();

        expect(copy, isNot(same(theme)));
        expectSameValues(copy, theme);
      });

      test('replaces every value it is given', () {
        final copy = ContextualRevealTheme.light().copyWith(
          barrierColor: customBarrier,
          surfaceColor: customSurface,
          popoverGap: customGap,
          fadeInDuration: customFadeIn,
          fadeOutDuration: customFadeOut,
          tapDwellDuration: customDwell,
          pageBackButton: customBackButton,
        );

        expectSameValues(copy, customTheme());
      });

      test('replaces one value and keeps the rest', () {
        final light = ContextualRevealTheme.light();

        final copy = light.copyWith(popoverGap: customGap);

        expect(copy.popoverGap, customGap);
        expectSameValues(copy.copyWith(popoverGap: light.popoverGap), light);
      });

      test('cannot clear pageBackButton', () {
        final theme = customTheme();

        // Passing null on purpose: null means "keep", not "clear".
        // ignore: avoid_redundant_argument_values
        final copy = theme.copyWith(pageBackButton: null);

        expect(copy.pageBackButton, same(customBackButton));
      });
    });

    group('lerp', () {
      test('returns this theme when other is null', () {
        final theme = customTheme();

        expect(theme.lerp(null, 0.5), same(theme));
      });

      test('interpolates the colours and the gap', () {
        final from = ContextualRevealTheme.light();
        final to = customTheme();
        const t = 0.25;

        final result = from.lerp(to, t);

        expect(
          result.barrierColor,
          Color.lerp(from.barrierColor, to.barrierColor, t),
        );
        expect(
          result.surfaceColor,
          Color.lerp(from.surfaceColor, to.surfaceColor, t),
        );
        expect(
          result.popoverGap,
          lerpDouble(from.popoverGap, to.popoverGap, t),
        );
      });

      test('takes durations and back button from this theme below half', () {
        final from = ContextualRevealTheme.light();
        final to = customTheme();

        final result = from.lerp(to, 0.49);

        expect(result.fadeInDuration, from.fadeInDuration);
        expect(result.fadeOutDuration, from.fadeOutDuration);
        expect(result.tapDwellDuration, from.tapDwellDuration);
        expect(result.pageBackButton, isNull);
      });

      test('takes durations and back button from other at half', () {
        final from = ContextualRevealTheme.light();
        final to = customTheme();

        final result = from.lerp(to, 0.5);

        expect(result.fadeInDuration, customFadeIn);
        expect(result.fadeOutDuration, customFadeOut);
        expect(result.tapDwellDuration, customDwell);
        expect(result.pageBackButton, same(customBackButton));
      });
    });
  });
}
