// packages/analog_clock_widget/test/clock_state_coverage_test.dart

// ignore_for_file: document_ignores, avoid_setters_without_getters

import 'package:analog_clock_widget/analog_clock_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

part '_clock_state_coverage_test_part.dart';

class _MockTimeProvider implements TimeProvider {
  _MockTimeProvider(this._currentTime);
  DateTime _currentTime;

  @override
  DateTime get now => _currentTime;

  set currentTime(DateTime time) => _currentTime = time;
}

class _AlternativeTimeProvider implements TimeProvider {
  const _AlternativeTimeProvider(this._currentTime);
  final DateTime _currentTime;

  @override
  DateTime get now => _currentTime;
}

ColorScheme _lightTheme(BuildContext context) => const ColorScheme.light();
ColorScheme _darkTheme(BuildContext context) => const ColorScheme.dark();

/// Hosts [clock] under an ambient [Theme] built from [scheme].
///
/// A bare [Theme] is used instead of `MaterialApp(theme:)` so a change of
/// scheme applies in one frame, with no cross-fade to pump through.
Widget _themed(ColorScheme scheme, Widget clock) => Directionality(
  textDirection: TextDirection.ltr,
  child: Theme(
    data: ThemeData.from(colorScheme: scheme),
    child: Center(child: clock),
  ),
);

/// The colour scheme the clock's own context resolves.
ColorScheme _ambientScheme(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(AnalogClock))).colorScheme;

/// The decoration that paints the clock's face and border.
BoxDecoration _clockDecoration(WidgetTester tester) {
  final container = tester.widget<Container>(
    find.descendant(
      of: find.byType(AnalogClock),
      matching: find.byType(Container),
    ),
  );
  return container.decoration! as BoxDecoration;
}

Color _faceColor(WidgetTester tester) => _clockDecoration(tester).color!;

Color _borderColor(WidgetTester tester) =>
    (_clockDecoration(tester).border! as Border).top.color;

void main() {
  group('AnalogClock State Coverage - service lifecycle', () {
    testWidgets('reinitializes service when utcMinuteOffset changes', (
      tester,
    ) async {
      final tp = _MockTimeProvider(DateTime.utc(2024, 8, 24, 15, 30));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnalogClock(
              radius: 100,
              timeProvider: tp,
              utcMinuteOffset: 0,
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnalogClock(
              radius: 100,
              timeProvider: tp,
              utcMinuteOffset: 120,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(AnalogClock), findsOneWidget);
    });

    testWidgets('reinitializes service when timeProvider changes', (
      tester,
    ) async {
      final tp1 = _MockTimeProvider(DateTime.utc(2024, 8, 24, 15, 30));
      final tp2 = _AlternativeTimeProvider(DateTime.utc(2024, 8, 24, 16));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AnalogClock(radius: 100, timeProvider: tp1)),
        ),
      );
      await tester.pump();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AnalogClock(radius: 100, timeProvider: tp2)),
        ),
      );
      await tester.pump();

      expect(find.byType(AnalogClock), findsOneWidget);
    });

    testWidgets('rebuilds the configuration when themeProvider changes', (
      tester,
    ) async {
      final tp = _MockTimeProvider(DateTime.utc(2024, 8, 24, 15, 30));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnalogClock(
              radius: 100,
              timeProvider: tp,
              themeProvider: _lightTheme,
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnalogClock(
              radius: 100,
              timeProvider: tp,
              themeProvider: _darkTheme,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(AnalogClock), findsOneWidget);
    });

    testWidgets('handles combined offset, provider, and theme changes', (
      tester,
    ) async {
      final tp1 = _MockTimeProvider(DateTime.utc(2024, 8, 24, 15, 30));
      final tp2 = _AlternativeTimeProvider(DateTime.utc(2024, 8, 24, 16));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnalogClock(
              radius: 100,
              timeProvider: tp1,
              utcMinuteOffset: 60,
              themeProvider: _lightTheme,
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnalogClock(
              radius: 100,
              timeProvider: tp2,
              utcMinuteOffset: 180,
              themeProvider: _darkTheme,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(AnalogClock), findsOneWidget);
    });

    testWidgets('handles null to non-null utcMinuteOffset change', (
      tester,
    ) async {
      final tp = _MockTimeProvider(DateTime.utc(2024, 8, 24, 15, 30));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AnalogClock(radius: 100, timeProvider: tp)),
        ),
      );
      await tester.pump();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnalogClock(
              radius: 100,
              timeProvider: tp,
              utcMinuteOffset: 240,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(AnalogClock), findsOneWidget);
    });
  });

  // Regression: the colour configuration used to be cached and only
  // invalidated in didUpdateWidget, so a change of the ambient theme left
  // the clock with the colours of the theme it was first built under.
  group('AnalogClock State Coverage - ambient theme', () {
    // The stock light and dark schemes share a secondary colour, so each
    // scheme here sets its own primary (the face, via primaryFixed) and
    // secondary (the border) to make every change observable.
    const light = ColorScheme.light(
      primary: Color(0xFF1A237E),
      secondary: Color(0xFF1B5E20),
    );
    const dark = ColorScheme.dark(
      primary: Color(0xFF9FA8DA),
      secondary: Color(0xFFA5D6A7),
    );

    // No colours of its own, so the face and border come from the theme.
    const themedStyle = ClockStyle();

    testWidgets('takes its face and border colours from the theme', (
      tester,
    ) async {
      final tp = _MockTimeProvider(DateTime.utc(2024, 8, 24, 15, 30));

      await tester.pumpWidget(
        _themed(
          light,
          AnalogClock(radius: 100, timeProvider: tp, style: themedStyle),
        ),
      );

      final scheme = _ambientScheme(tester);
      expect(_faceColor(tester), scheme.primaryFixed);
      expect(_borderColor(tester), scheme.secondary);
    });

    testWidgets('recolours when the theme changes under an unchanged widget', (
      tester,
    ) async {
      final tp = _MockTimeProvider(DateTime.utc(2024, 8, 24, 15, 30));
      // One instance for both frames: the state is not handed a new
      // widget, so only its dependency on the theme can rebuild it.
      final clock = AnalogClock(
        radius: 100,
        timeProvider: tp,
        style: themedStyle,
      );

      await tester.pumpWidget(_themed(light, clock));
      final lightFace = _faceColor(tester);
      final lightBorder = _borderColor(tester);

      await tester.pumpWidget(_themed(dark, clock));

      final scheme = _ambientScheme(tester);
      expect(_faceColor(tester), scheme.primaryFixed);
      expect(_borderColor(tester), scheme.secondary);
      // The two schemes really do differ, so the above is a real change.
      expect(_faceColor(tester), isNot(lightFace));
      expect(_borderColor(tester), isNot(lightBorder));
    });

    testWidgets('recolours when the theme changes under an equal new widget', (
      tester,
    ) async {
      final tp = _MockTimeProvider(DateTime.utc(2024, 8, 24, 15, 30));
      AnalogClock clock() =>
          AnalogClock(radius: 100, timeProvider: tp, style: themedStyle);

      await tester.pumpWidget(_themed(light, clock()));
      final lightFace = _faceColor(tester);

      await tester.pumpWidget(_themed(dark, clock()));

      expect(_faceColor(tester), _ambientScheme(tester).primaryFixed);
      expect(_faceColor(tester), isNot(lightFace));
    });

    testWidgets('follows the theme back again', (tester) async {
      final tp = _MockTimeProvider(DateTime.utc(2024, 8, 24, 15, 30));
      final clock = AnalogClock(
        radius: 100,
        timeProvider: tp,
        style: themedStyle,
      );

      await tester.pumpWidget(_themed(light, clock));
      final lightFace = _faceColor(tester);
      await tester.pumpWidget(_themed(dark, clock));
      await tester.pumpWidget(_themed(light, clock));

      expect(_faceColor(tester), lightFace);
    });

    testWidgets('keeps colours the style sets itself and still follows the '
        'theme for the rest', (tester) async {
      final tp = _MockTimeProvider(DateTime.utc(2024, 8, 24, 15, 30));
      // The default style fixes the face to white and leaves the border
      // to the theme.
      final clock = AnalogClock(radius: 100, timeProvider: tp);

      await tester.pumpWidget(_themed(light, clock));
      final lightBorder = _borderColor(tester);
      expect(_faceColor(tester), Colors.white);

      await tester.pumpWidget(_themed(dark, clock));

      expect(_faceColor(tester), Colors.white);
      expect(_borderColor(tester), _ambientScheme(tester).secondary);
      expect(_borderColor(tester), isNot(lightBorder));
    });
  });

  _runStateCoveragePartTwo();
}
