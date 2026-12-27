// packages/demo/test/src/sequenced_animations_demo/sequenced_animations_demo_test.dart

import 'package:demo/demo.dart' show SequencedAnimationsDemo;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sequenced_animations/sequenced_animations.dart'
    show SequencedGrow, SequencedOpacity, SequencedRotation;

const _play = 'Play';
const _rewind = 'Rewind';
const _pause = 'Pause';
const _loop = 'Loop';

const _oneSecond = Duration(seconds: 1);

/// The demo's whole timeline: every sequence totals three seconds.
const _timeline = Duration(seconds: 3);

/// Tolerance for values read part-way through the timeline.
const _epsilon = 0.01;

Future<void> _pumpDemo(WidgetTester tester) {
  // Constructed at runtime so the constructor counts towards coverage.
  // ignore: prefer_const_constructors
  final Widget demo = SequencedAnimationsDemo();
  return tester.pumpWidget(MaterialApp(home: Scaffold(body: demo)));
}

/// Taps a transport button and pumps the frame that starts its effect.
Future<void> _press(WidgetTester tester, String button) async {
  await tester.tap(find.text(button));
  await tester.pump();
}

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find
          .descendant(
            of: find.byType(SequencedOpacity),
            matching: find.byType(FadeTransition),
          )
          .first,
    )
    .opacity
    .value;

double _turns(WidgetTester tester) => tester
    .widget<RotationTransition>(
      find
          .descendant(
            of: find.byType(SequencedRotation),
            matching: find.byType(RotationTransition),
          )
          .first,
    )
    .turns
    .value;

double _scale(WidgetTester tester) => tester
    .widget<ScaleTransition>(
      find
          .descendant(
            of: find.byType(SequencedGrow),
            matching: find.byType(ScaleTransition),
          )
          .first,
    )
    .scale
    .value;

void main() {
  group('SequencedAnimationsDemo', () {
    testWidgets('nests the logo in opacity, rotation and grow sequences', (
      tester,
    ) async {
      await _pumpDemo(tester);

      expect(
        find.descendant(
          of: find.byType(SequencedOpacity),
          matching: find.descendant(
            of: find.byType(SequencedRotation),
            matching: find.descendant(
              of: find.byType(SequencedGrow),
              matching: find.byType(FlutterLogo),
            ),
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('offers Play, Rewind, Pause and Loop', (tester) async {
      await _pumpDemo(tester);

      for (final label in <String>[_play, _rewind, _pause, _loop]) {
        expect(find.widgetWithText(FilledButton, label), findsOneWidget);
      }
    });

    testWidgets('rests at the start of every sequence until played', (
      tester,
    ) async {
      await _pumpDemo(tester);
      await tester.pump(_oneSecond);

      expect(_opacity(tester), 0);
      expect(_turns(tester), 0);
      expect(_scale(tester), 0.25);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('Play drives all three sequences along one timeline', (
      tester,
    ) async {
      await _pumpDemo(tester);

      await _press(tester, _play);

      await tester.pump(_oneSecond);
      expect(_opacity(tester), closeTo(1, _epsilon));
      expect(_turns(tester), closeTo(0.25, _epsilon));
      expect(_scale(tester), greaterThan(0.25));
      expect(_scale(tester), lessThan(1.5));

      await tester.pump(_oneSecond);
      expect(_opacity(tester), closeTo(0.3, _epsilon));
      expect(_turns(tester), closeTo(0.5, _epsilon));
      expect(_scale(tester), closeTo(1.5, _epsilon));

      await tester.pump(_oneSecond);
      await tester.pumpAndSettle();
      expect(_opacity(tester), 1);
      expect(_turns(tester), 1);
      expect(_scale(tester), 1);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('Play restarts from the beginning', (tester) async {
      await _pumpDemo(tester);
      await _press(tester, _play);
      await tester.pump(_timeline);
      await tester.pumpAndSettle();
      expect(_turns(tester), 1);

      await _press(tester, _play);

      expect(_turns(tester), 0);

      await tester.pump(_oneSecond);
      expect(_turns(tester), closeTo(0.25, _epsilon));

      await tester.pump(_timeline);
      await tester.pumpAndSettle();
    });

    testWidgets('Pause holds the current position', (tester) async {
      await _pumpDemo(tester);
      await _press(tester, _play);
      await tester.pump(_oneSecond);

      await _press(tester, _pause);
      final pausedTurns = _turns(tester);

      await tester.pump(_oneSecond);
      await tester.pumpAndSettle();

      expect(pausedTurns, closeTo(0.25, _epsilon));
      expect(_turns(tester), pausedTurns);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('Rewind plays back to the start', (tester) async {
      await _pumpDemo(tester);
      await _press(tester, _play);
      await tester.pump(_timeline);
      await tester.pumpAndSettle();

      await _press(tester, _rewind);

      await tester.pump(_oneSecond);
      expect(_turns(tester), closeTo(0.5, _epsilon));

      await tester.pump(_timeline);
      await tester.pumpAndSettle();
      expect(_opacity(tester), 0);
      expect(_turns(tester), 0);
      expect(_scale(tester), 0.25);
    });

    testWidgets('Loop keeps playing until paused', (tester) async {
      await _pumpDemo(tester);

      await _press(tester, _loop);

      // Well past one timeline: a single play would have finished.
      await tester.pump(_timeline);
      await tester.pump(_timeline);
      await tester.pump(_oneSecond);
      expect(tester.hasRunningAnimations, isTrue);

      await _press(tester, _pause);
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('disposes its controller with the widget', (tester) async {
      await _pumpDemo(tester);
      await _press(tester, _loop);
      await tester.pump(_oneSecond);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(_oneSecond);

      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.takeException(), isNull);
    });
  });
}
