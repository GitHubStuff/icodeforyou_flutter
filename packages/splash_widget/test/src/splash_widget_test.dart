// packages/splash_widget/test/src/splash_widget_test.dart

import 'dart:async' show Completer, runZonedGuarded;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splash_widget/splash_widget.dart' show SplashWidget;
import 'package:status_bar_visibility_abstract/status_bar_visibility_abstract.dart'
    show StatusBarVisibilityAbstract;

const _contentKey = Key('splash_content');
const _oneSecond = Duration(seconds: 1);
const _halfSecond = Duration(milliseconds: 500);
const _quarterSecond = Duration(milliseconds: 250);

/// An [AnimationController] reaches its end value at its duration, but only
/// reports completion on the first frame after it.
const _oneFrame = Duration(milliseconds: 1);

/// Records every visibility request and answers as configured.
class _StatusBarVisibilityMock implements StatusBarVisibilityAbstract {
  _StatusBarVisibilityMock({
    this.initialized = false,
    this.isSupported = true,
    this.error,
    this.gate,
  });

  bool initialized;

  /// The result of every request.
  final bool isSupported;

  /// When non-null, every request fails with this error.
  final Error? error;

  /// When non-null, every request stays pending until this completes.
  final Completer<void>? gate;

  final List<bool> initializeCalls = [];
  final List<bool> setCalls = [];

  @override
  bool isInitialized() => initialized;

  @override
  bool isBarHidden() => throw UnimplementedError();

  @override
  Future<bool> initialize({required bool isHidden}) async {
    initializeCalls.add(isHidden);
    final result = await _answer();
    initialized = result;
    return result;
  }

  @override
  Future<bool> setStatusBarVisibility({required bool isHidden}) {
    setCalls.add(isHidden);
    return _answer();
  }

  Future<bool> _answer() async {
    final failure = error;
    if (failure != null) throw failure;
    await gate?.future;
    return isSupported;
  }
}

Future<void> _pumpSplash(
  WidgetTester tester, {
  StatusBarVisibilityAbstract? statusBarVisibility,
  Duration duration = _oneSecond,
  VoidCallback? onCompleted,
}) => tester.pumpWidget(
  SplashWidget(
    splashContent: const SizedBox(key: _contentKey, width: 100, height: 50),
    duration: duration,
    statusBarVisibility: statusBarVisibility ?? _StatusBarVisibilityMock(),
    onCompleted: onCompleted ?? () {},
  ),
);

/// The one [T] that the splash builds.
T _inSplash<T extends Widget>(WidgetTester tester) => tester.widget<T>(
  find.descendant(of: find.byType(SplashWidget), matching: find.byType(T)),
);

double _opacity(WidgetTester tester) =>
    _inSplash<FadeTransition>(tester).opacity.value;

double _turns(WidgetTester tester) =>
    _inSplash<RotationTransition>(tester).turns.value;

double _scale(WidgetTester tester) =>
    _inSplash<ScaleTransition>(tester).scale.value;

void main() {
  group('SplashWidget layout', () {
    testWidgets('fills the screen with opaque black', (tester) async {
      await _pumpSplash(tester);

      final background = find.descendant(
        of: find.byType(SplashWidget),
        matching: find.byType(ColoredBox),
      );

      expect(
        _inSplash<ColoredBox>(tester).color,
        const Color(0xFF000000),
      );
      expect(
        tester.getSize(background),
        tester.view.physicalSize / tester.view.devicePixelRatio,
      );
    });

    testWidgets('keeps the content centered while it animates', (tester) async {
      await _pumpSplash(tester);
      final center = tester.getCenter(find.byType(SplashWidget));

      for (var elapsed = 0; elapsed < 4; elapsed++) {
        await tester.pump(_quarterSecond);

        expect(
          tester.getCenter(find.byKey(_contentKey)),
          offsetMoreOrLessEquals(center),
        );
      }
    });
  });

  group('SplashWidget animations', () {
    testWidgets('start transparent, unrotated and at zero size', (
      tester,
    ) async {
      await _pumpSplash(tester);

      expect(_opacity(tester), 0);
      expect(_turns(tester), 0);
      expect(_scale(tester), 0);
    });

    testWidgets('run concurrently', (tester) async {
      await _pumpSplash(tester);
      await tester.pump(_halfSecond);

      expect(_opacity(tester), moreOrLessEquals(0.5));
      expect(_turns(tester), moreOrLessEquals(5));
      expect(_scale(tester), moreOrLessEquals(0.5));
    });

    testWidgets('end opaque, after ten turns and at full size', (tester) async {
      await _pumpSplash(tester);
      await tester.pump(_oneSecond);

      expect(_opacity(tester), 1);
      expect(_turns(tester), 10);
      expect(_scale(tester), 1);
    });

    testWidgets('are not restarted by a rebuild', (tester) async {
      await _pumpSplash(tester);
      await tester.pump(_halfSecond);

      await _pumpSplash(tester);
      await tester.pump(_quarterSecond);

      expect(_opacity(tester), moreOrLessEquals(0.75));
    });
  });

  group('SplashWidget onCompleted', () {
    testWidgets('fires once, when the animations end', (tester) async {
      var calls = 0;
      await _pumpSplash(tester, onCompleted: () => calls++);

      await tester.pump(_oneSecond);
      expect(calls, 0);

      await tester.pump(_oneFrame);
      expect(calls, 1);

      await tester.pump(_oneSecond);
      expect(calls, 1);
    });

    testWidgets('leaves the finished splash on screen', (tester) async {
      await _pumpSplash(tester);
      await tester.pump(_oneSecond);
      await tester.pump(_oneFrame);

      expect(find.byKey(_contentKey), findsOneWidget);
      expect(_opacity(tester), 1);
    });

    testWidgets('does not fire when removed before the end', (tester) async {
      var calls = 0;
      await _pumpSplash(tester, onCompleted: () => calls++);
      await tester.pump(_halfSecond);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(_oneSecond);

      expect(calls, 0);
    });

    testWidgets('fires early when the platform disables animations', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      var calls = 0;
      await _pumpSplash(tester, onCompleted: () => calls++);

      await tester.pump(_halfSecond);

      expect(calls, 1);
    });
  });

  group('SplashWidget with a changed duration', () {
    testWidgets('plays the rest at the new pace', (tester) async {
      var calls = 0;
      void onCompleted() => calls++;
      await _pumpSplash(tester, onCompleted: onCompleted);
      await tester.pump(_halfSecond);

      // Half of the splash is left, which now takes one second.
      await _pumpSplash(
        tester,
        duration: _oneSecond * 2,
        onCompleted: onCompleted,
      );
      expect(_opacity(tester), moreOrLessEquals(0.5));

      await tester.pump(_halfSecond);
      expect(_opacity(tester), moreOrLessEquals(0.75));
      expect(calls, 0);

      await tester.pump(_halfSecond);
      await tester.pump(_oneFrame);
      expect(_opacity(tester), 1);
      expect(calls, 1);
    });

    testWidgets('does not replay a finished splash', (tester) async {
      var calls = 0;
      void onCompleted() => calls++;
      await _pumpSplash(tester, onCompleted: onCompleted);
      await tester.pump(_oneSecond);
      await tester.pump(_oneFrame);

      await _pumpSplash(
        tester,
        duration: _oneSecond * 2,
        onCompleted: onCompleted,
      );
      await tester.pump(_oneSecond * 3);

      expect(_opacity(tester), 1);
      expect(calls, 1);
    });
  });

  group('SplashWidget status bar', () {
    testWidgets('initializes an uninitialized service as hidden', (
      tester,
    ) async {
      final statusBar = _StatusBarVisibilityMock();

      await _pumpSplash(tester, statusBarVisibility: statusBar);

      expect(statusBar.initializeCalls, [true]);
      expect(statusBar.setCalls, isEmpty);
    });

    testWidgets('hides the bar through an initialized service', (tester) async {
      final statusBar = _StatusBarVisibilityMock(initialized: true);

      await _pumpSplash(tester, statusBarVisibility: statusBar);

      expect(statusBar.initializeCalls, isEmpty);
      expect(statusBar.setCalls, [true]);
    });

    testWidgets('is hidden once and never shown again', (tester) async {
      final statusBar = _StatusBarVisibilityMock(initialized: true);

      await _pumpSplash(tester, statusBarVisibility: statusBar);
      await _pumpSplash(tester, statusBarVisibility: statusBar);
      await tester.pump(_oneSecond);
      await tester.pump(_oneFrame);
      await tester.pumpWidget(const SizedBox());

      expect(statusBar.initializeCalls, isEmpty);
      expect(statusBar.setCalls, [true]);
    });

    testWidgets('may be unsupported by the platform', (tester) async {
      var calls = 0;
      await _pumpSplash(
        tester,
        statusBarVisibility: _StatusBarVisibilityMock(isSupported: false),
        onCompleted: () => calls++,
      );

      await tester.pump(_oneSecond);
      await tester.pump(_oneFrame);

      expect(calls, 1);
    });

    testWidgets('does not delay the animations', (tester) async {
      var calls = 0;
      await _pumpSplash(
        tester,
        statusBarVisibility: _StatusBarVisibilityMock(gate: Completer<void>()),
        onCompleted: () => calls++,
      );

      await tester.pump(_oneSecond);
      await tester.pump(_oneFrame);

      expect(calls, 1);
    });

    testWidgets('surfaces a failure without stopping the splash', (
      tester,
    ) async {
      final failure = StateError('platform failure');
      final uncaught = <Object>[];
      var calls = 0;

      // The splash is built inside this zone, so its uncaught asynchronous
      // error is recorded here instead of failing the test.
      await runZonedGuarded(
        () => _pumpSplash(
          tester,
          statusBarVisibility: _StatusBarVisibilityMock(error: failure),
          onCompleted: () => calls++,
        ),
        (error, _) => uncaught.add(error),
      );
      await tester.pump(_oneSecond);
      await tester.pump(_oneFrame);

      expect(uncaught, [failure]);
      expect(calls, 1);
    });
  });
}
