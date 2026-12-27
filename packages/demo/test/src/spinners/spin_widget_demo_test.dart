// packages/demo/test/src/spinners/spin_widget_demo_test.dart

import 'dart:convert' show base64Decode;
import 'dart:typed_data' show ByteData;

import 'package:demo/demo.dart' show SpinWidgetDemo;
import 'package:flutter/services.dart'
    show CachingAssetBundle, StandardMessageCodec;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spinners/spinners.dart' show PlatformSpinner, SpinWidget;

const _start = 'start()';
const _startAt90 = 'start(angle: 90)';
const _resume = 'resume()';
const _stop = 'stop()';
const _reset = 'reset()';
const _resetTo180 = 'reset(angle: 180)';
const _reverse = 'reverse direction';

/// A quarter turn at the demo's initial 10 rpm (six seconds per turn).
const _quarterTurn = Duration(milliseconds: 1500);

/// Tall enough to lay the whole demo out without scrolling.
const _surface = Size(800, 1400);

/// A 1 x 1 transparent PNG.
const _transparentPng =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAC'
    'hwGA60e6kgAAAABJRU5ErkJggg==';

/// Serves an empty asset manifest and the same tiny image for every key.
///
/// The demo shows logo spinners whose images come from another package.
/// These tests are about the demo's own behaviour, so they do not depend
/// on which assets happen to be in this package's test bundle.
class _StubAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key.startsWith('AssetManifest')) {
      return const StandardMessageCodec().encodeMessage(
        <String, Object>{},
      )!;
    }
    return ByteData.sublistView(base64Decode(_transparentPng));
  }
}

/// Pumps the demo. Never settle afterwards: its uncontrolled spinners and
/// platform indicators animate for ever.
Future<void> _pumpDemo(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(_surface);
  addTearDown(() => tester.binding.setSurfaceSize(null));

  // Constructed at runtime so the constructor counts towards coverage.
  // ignore: prefer_const_constructors
  final Widget demo = SpinWidgetDemo();
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: _StubAssetBundle(),
      child: MaterialApp(home: Scaffold(body: demo)),
    ),
  );
}

/// Taps a button and pumps the frame that applies its effect.
Future<void> _press(WidgetTester tester, String button) async {
  await tester.tap(find.text(button));
  await tester.pump();
}

Slider _slider(WidgetTester tester) =>
    tester.widget<Slider>(find.byType(Slider));

void main() {
  group('SpinWidgetDemo', () {
    testWidgets('shows the platform spinners and both SpinWidget sections', (
      tester,
    ) async {
      await _pumpDemo(tester);

      expect(find.text('My Sized Spinner'), findsOneWidget);
      expect(find.byType(PlatformSpinner), findsNWidgets(4));
      expect(find.text('Controlled'), findsOneWidget);
      expect(find.text('Uncontrolled'), findsOneWidget);
      expect(
        find.widgetWithIcon(SpinWidget, Icons.settings),
        findsOneWidget,
      );
      expect(
        find.widgetWithIcon(SpinWidget, Icons.refresh),
        findsOneWidget,
      );
    });

    testWidgets('starts stopped at 0° and 10 rpm clockwise', (tester) async {
      await _pumpDemo(tester);

      expect(find.text('Stopped at 0.0°'), findsOneWidget);
      expect(find.text('Last stop() returned 0.0°'), findsOneWidget);
      expect(find.text('rpm: 10.0 (clockwise)'), findsOneWidget);
      expect(_slider(tester).value, 10);
    });

    testWidgets('offers every controller action', (tester) async {
      await _pumpDemo(tester);

      for (final label in <String>[
        _start,
        _startAt90,
        _resume,
        _stop,
        _reset,
        _resetTo180,
        _reverse,
      ]) {
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets('start() spins from 0°', (tester) async {
      await _pumpDemo(tester);

      await _press(tester, _start);
      expect(find.text('Spinning at 10.0 rpm'), findsOneWidget);

      await tester.pump(_quarterTurn);
      await _press(tester, _stop);

      expect(find.text('Stopped at 90.0°'), findsOneWidget);
    });

    testWidgets('start(angle: 90) spins from 90°', (tester) async {
      await _pumpDemo(tester);

      await _press(tester, _startAt90);
      expect(find.text('Spinning at 10.0 rpm'), findsOneWidget);

      await _press(tester, _stop);

      expect(find.text('Stopped at 90.0°'), findsOneWidget);
    });

    testWidgets('stop() reports the angle it stopped at', (tester) async {
      await _pumpDemo(tester);
      await _press(tester, _start);
      await tester.pump(_quarterTurn);

      await _press(tester, _stop);

      expect(find.text('Stopped at 90.0°'), findsOneWidget);
      expect(find.text('Last stop() returned 90.0°'), findsOneWidget);
    });

    testWidgets('resume() starts when nothing has been started', (
      tester,
    ) async {
      await _pumpDemo(tester);

      await _press(tester, _resume);

      expect(find.text('Spinning at 10.0 rpm'), findsOneWidget);
    });

    testWidgets('resume() continues from where stop() left off', (
      tester,
    ) async {
      await _pumpDemo(tester);
      await _press(tester, _start);
      await tester.pump(_quarterTurn);
      await _press(tester, _stop);

      await _press(tester, _resume);
      expect(find.text('Spinning at 10.0 rpm'), findsOneWidget);

      await tester.pump(_quarterTurn);
      await _press(tester, _stop);

      expect(find.text('Stopped at 180.0°'), findsOneWidget);
    });

    testWidgets('reset() stops at the last start angle', (tester) async {
      await _pumpDemo(tester);
      await _press(tester, _startAt90);
      await tester.pump(_quarterTurn);

      await _press(tester, _reset);

      expect(find.text('Stopped at 90.0°'), findsOneWidget);
    });

    testWidgets('reset(angle: 180) stops at 180°', (tester) async {
      await _pumpDemo(tester);
      await _press(tester, _start);
      await tester.pump(_quarterTurn);

      await _press(tester, _resetTo180);

      expect(find.text('Stopped at 180.0°'), findsOneWidget);
    });

    testWidgets('reverse direction flips the sign of rpm', (tester) async {
      await _pumpDemo(tester);

      await _press(tester, _reverse);
      expect(find.text('rpm: -10.0 (counter-clockwise)'), findsOneWidget);
      expect(_slider(tester).value, 10);

      await _press(tester, _start);
      await tester.pump(_quarterTurn);
      await _press(tester, _stop);
      expect(find.text('Stopped at 270.0°'), findsOneWidget);

      await _press(tester, _reverse);
      expect(find.text('rpm: 10.0 (clockwise)'), findsOneWidget);
    });

    testWidgets('the slider sets the speed and keeps the direction', (
      tester,
    ) async {
      await _pumpDemo(tester);

      _slider(tester).onChanged!(60);
      await tester.pump();
      expect(find.text('rpm: 60.0 (clockwise)'), findsOneWidget);
      expect(_slider(tester).value, 60);

      await _press(tester, _reverse);
      _slider(tester).onChanged!(30);
      await tester.pump();
      expect(find.text('rpm: -30.0 (counter-clockwise)'), findsOneWidget);
      expect(_slider(tester).value, 30);
    });

    testWidgets('shows the new speed while spinning', (tester) async {
      await _pumpDemo(tester);
      await _press(tester, _start);

      _slider(tester).onChanged!(20);
      await tester.pump();

      expect(find.text('Spinning at 20.0 rpm'), findsOneWidget);
    });

    testWidgets('disposes its controller with the widget', (tester) async {
      await _pumpDemo(tester);
      await _press(tester, _start);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));

      expect(tester.takeException(), isNull);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
