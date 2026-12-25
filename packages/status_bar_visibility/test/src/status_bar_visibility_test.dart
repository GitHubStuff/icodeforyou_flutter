// packages/status_bar_visibility/test/src/status_bar_visibility_test.dart

import 'dart:async' show Completer;

import 'package:custom_errors/custom_errors.dart'
    show AlreadyInitializedError, NotInitializedError, PluginError;
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_tools/platform_tools.dart' show OSPlatform;
import 'package:status_bar_android/status_bar_android.dart'
    show StatusBarAndroidPlatform;
import 'package:status_bar_ios/status_bar_ios.dart' show StatusBarIosPlatform;
import 'package:status_bar_visibility/status_bar_visibility.dart' show StatusBarVisibility;

/// Records every call made through the Android plugin's platform seam.
///
/// Extends (not merely implements) [StatusBarAndroidPlatform] so the
/// token check in the `instance` setter accepts it.
class _FakeAndroidPlatform extends StatusBarAndroidPlatform {
  /// When non-null, [setVisibility] completes with this error.
  Object? error;

  /// When non-null, [setVisibility] stays pending until this completes,
  /// which holds a call in flight.
  Completer<void>? gate;

  final List<bool> received = <bool>[];

  @override
  Future<void> setVisibility({required bool isHidden}) {
    received.add(isHidden);
    final failure = error;
    if (failure != null) return Future<void>.error(failure);
    final pending = gate;
    if (pending != null) return pending.future;
    return Future<void>.value();
  }
}

/// Records every call made through the iOS plugin's platform seam.
///
/// Extends (not merely implements) [StatusBarIosPlatform] so the token
/// check in the `instance` setter accepts it.
class _FakeIosPlatform extends StatusBarIosPlatform {
  /// When non-null, [setVisibility] completes with this error.
  Object? error;

  final List<bool> received = <bool>[];

  @override
  Future<void> setVisibility({required bool isHidden}) {
    received.add(isHidden);
    final failure = error;
    if (failure != null) return Future<void>.error(failure);
    return Future<void>.value();
  }
}

/// Every [OSPlatform] the facade reports as unsupported.
const List<OSPlatform> _unsupportedPlatforms = <OSPlatform>[
  OSPlatform.fuchsia,
  OSPlatform.linux,
  OSPlatform.macOS,
  OSPlatform.web,
  OSPlatform.windows,
];

void main() {
  late StatusBarAndroidPlatform originalAndroid;
  late StatusBarIosPlatform originalIos;
  late _FakeAndroidPlatform androidPlatform;
  late _FakeIosPlatform iosPlatform;
  late StatusBarVisibility sut;

  setUp(() {
    originalAndroid = StatusBarAndroidPlatform.instance;
    originalIos = StatusBarIosPlatform.instance;
    androidPlatform = _FakeAndroidPlatform();
    iosPlatform = _FakeIosPlatform();
    StatusBarAndroidPlatform.instance = androidPlatform;
    StatusBarIosPlatform.instance = iosPlatform;
    sut = StatusBarVisibility()..reset();
  });

  tearDown(() {
    sut.reset();
    OSPlatform.override();
    StatusBarAndroidPlatform.instance = originalAndroid;
    StatusBarIosPlatform.instance = originalIos;
  });

  group('isInitialized', () {
    test('is false before initialize', () {
      expect(sut.isInitialized(), isFalse);
    });

    test('is true after a successful initialize', () async {
      OSPlatform.override(to: OSPlatform.android);

      await sut.initialize(isHidden: true);

      expect(sut.isInitialized(), isTrue);
    });
  });

  group('isBarHidden', () {
    test('throws NotInitializedError before initialize', () {
      expect(
        sut.isBarHidden,
        throwsA(
          isA<NotInitializedError>().having(
            (e) => e.message,
            'message',
            'StatusBarVisibility',
          ),
        ),
      );
    });

    test('returns true after initialize(isHidden: true)', () async {
      OSPlatform.override(to: OSPlatform.android);

      await sut.initialize(isHidden: true);

      expect(sut.isBarHidden(), isTrue);
    });

    test('returns false after initialize(isHidden: false)', () async {
      OSPlatform.override(to: OSPlatform.android);

      await sut.initialize(isHidden: false);

      expect(sut.isBarHidden(), isFalse);
    });
  });

  group('initialize', () {
    test('dispatches to the Android plugin on Android', () async {
      OSPlatform.override(to: OSPlatform.android);

      final result = await sut.initialize(isHidden: true);

      expect(result, isTrue);
      expect(androidPlatform.received, <bool>[true]);
      expect(iosPlatform.received, isEmpty);
    });

    test('dispatches to the iOS plugin on iOS', () async {
      OSPlatform.override(to: OSPlatform.iOS);

      final result = await sut.initialize(isHidden: false);

      expect(result, isTrue);
      expect(iosPlatform.received, <bool>[false]);
      expect(androidPlatform.received, isEmpty);
      expect(sut.isInitialized(), isTrue);
      expect(sut.isBarHidden(), isFalse);
    });

    for (final platform in _unsupportedPlatforms) {
      test(
        'returns false and stays uninitialized on ${platform.name}',
        () async {
          OSPlatform.override(to: platform);

          final result = await sut.initialize(isHidden: true);

          expect(result, isFalse);
          expect(androidPlatform.received, isEmpty);
          expect(iosPlatform.received, isEmpty);
          expect(sut.isInitialized(), isFalse);
          expect(sut.isBarHidden, throwsA(isA<NotInitializedError>()));
        },
      );
    }

    test('throws AlreadyInitializedError on a second call', () async {
      OSPlatform.override(to: OSPlatform.android);
      await sut.initialize(isHidden: true);

      await expectLater(
        sut.initialize(isHidden: false),
        throwsA(isA<AlreadyInitializedError>()),
      );

      expect(androidPlatform.received, <bool>[true]);
      expect(sut.isBarHidden(), isTrue);
    });

    test('throws PluginError when the Android plugin throws', () async {
      OSPlatform.override(to: OSPlatform.android);
      androidPlatform.error = PlatformException(code: 'NO_ACTIVITY');

      await expectLater(
        sut.initialize(isHidden: true),
        throwsA(
          isA<PluginError>().having(
            (e) => e.message,
            'message',
            allOf(contains('StatusBarVisibility'), contains('NO_ACTIVITY')),
          ),
        ),
      );

      expect(sut.isInitialized(), isFalse);
      expect(sut.isBarHidden, throwsA(isA<NotInitializedError>()));
    });

    test('throws PluginError when the iOS plugin throws', () async {
      OSPlatform.override(to: OSPlatform.iOS);
      iosPlatform.error = PlatformException(code: 'NO_VIEW_CONTROLLER');

      await expectLater(
        sut.initialize(isHidden: true),
        throwsA(isA<PluginError>()),
      );

      expect(sut.isInitialized(), isFalse);
    });

    test('does not wrap an Error thrown by the plugin', () async {
      OSPlatform.override(to: OSPlatform.android);
      final error = StateError('not an Exception');
      androidPlatform.error = error;

      await expectLater(
        sut.initialize(isHidden: true),
        throwsA(same(error)),
      );

      expect(sut.isInitialized(), isFalse);
    });

    test('throws AlreadyInitializedError while another call is in flight, '
        'and the first call still completes', () async {
      OSPlatform.override(to: OSPlatform.android);
      final gate = Completer<void>();
      androidPlatform.gate = gate;

      final first = sut.initialize(isHidden: true);

      await expectLater(
        sut.initialize(isHidden: false),
        throwsA(isA<AlreadyInitializedError>()),
      );
      expect(sut.isInitialized(), isFalse);
      expect(androidPlatform.received, <bool>[true]);

      gate.complete();

      expect(await first, isTrue);
      expect(androidPlatform.received, <bool>[true]);
      expect(sut.isInitialized(), isTrue);
      expect(sut.isBarHidden(), isTrue);
    });

    test('can be called again after the plugin threw', () async {
      OSPlatform.override(to: OSPlatform.android);
      androidPlatform.error = PlatformException(code: 'NO_ACTIVITY');
      await expectLater(
        sut.initialize(isHidden: true),
        throwsA(isA<PluginError>()),
      );
      androidPlatform.error = null;

      final result = await sut.initialize(isHidden: false);

      expect(result, isTrue);
      expect(sut.isInitialized(), isTrue);
      expect(sut.isBarHidden(), isFalse);
    });

    test('can be called again after an unsupported platform', () async {
      OSPlatform.override(to: OSPlatform.linux);
      expect(await sut.initialize(isHidden: true), isFalse);
      OSPlatform.override(to: OSPlatform.android);

      final result = await sut.initialize(isHidden: true);

      expect(result, isTrue);
      expect(sut.isInitialized(), isTrue);
    });
  });

  group('setStatusBarVisibility', () {
    test('throws NotInitializedError before initialize', () async {
      OSPlatform.override(to: OSPlatform.android);

      await expectLater(
        sut.setStatusBarVisibility(isHidden: true),
        throwsA(
          isA<NotInitializedError>().having(
            (e) => e.message,
            'message',
            'StatusBarVisibility',
          ),
        ),
      );

      expect(androidPlatform.received, isEmpty);
    });

    test('dispatches to the Android plugin and tracks the value', () async {
      OSPlatform.override(to: OSPlatform.android);
      await sut.initialize(isHidden: true);

      final result = await sut.setStatusBarVisibility(isHidden: false);

      expect(result, isTrue);
      expect(androidPlatform.received, <bool>[true, false]);
      expect(iosPlatform.received, isEmpty);
      expect(sut.isInitialized(), isTrue);
      expect(sut.isBarHidden(), isFalse);
    });

    test('dispatches to the iOS plugin and tracks the value', () async {
      OSPlatform.override(to: OSPlatform.iOS);
      await sut.initialize(isHidden: false);

      final result = await sut.setStatusBarVisibility(isHidden: true);

      expect(result, isTrue);
      expect(iosPlatform.received, <bool>[false, true]);
      expect(androidPlatform.received, isEmpty);
      expect(sut.isInitialized(), isTrue);
      expect(sut.isBarHidden(), isTrue);
    });

    test('throws PluginError and keeps the last value when the plugin '
        'throws', () async {
      OSPlatform.override(to: OSPlatform.android);
      await sut.initialize(isHidden: true);
      androidPlatform.error = PlatformException(code: 'NO_ACTIVITY');

      await expectLater(
        sut.setStatusBarVisibility(isHidden: false),
        throwsA(
          isA<PluginError>().having(
            (e) => e.message,
            'message',
            allOf(contains('StatusBarVisibility'), contains('NO_ACTIVITY')),
          ),
        ),
      );

      expect(sut.isInitialized(), isTrue);
      expect(sut.isBarHidden(), isTrue);
    });

    test('returns false, stays initialized and keeps the last value when '
        'the platform becomes unsupported', () async {
      OSPlatform.override(to: OSPlatform.android);
      await sut.initialize(isHidden: true);
      OSPlatform.override(to: OSPlatform.linux);

      final result = await sut.setStatusBarVisibility(isHidden: false);

      expect(result, isFalse);
      expect(androidPlatform.received, <bool>[true]);
      expect(sut.isInitialized(), isTrue);
      expect(sut.isBarHidden(), isTrue);
    });
  });

  group('reset', () {
    test('returns the state to uninitialized', () async {
      OSPlatform.override(to: OSPlatform.android);
      await sut.initialize(isHidden: true);

      sut.reset();

      expect(sut.isInitialized(), isFalse);
      expect(sut.isBarHidden, throwsA(isA<NotInitializedError>()));
    });

    test('allows initialize to be called again', () async {
      OSPlatform.override(to: OSPlatform.android);
      await sut.initialize(isHidden: true);
      sut.reset();

      final result = await sut.initialize(isHidden: false);

      expect(result, isTrue);
      expect(sut.isBarHidden(), isFalse);
    });
  });

  group('shared state', () {
    test('is visible through every instance', () async {
      OSPlatform.override(to: OSPlatform.android);
      await sut.initialize(isHidden: true);

      final other = StatusBarVisibility();

      expect(other.isInitialized(), isTrue);
      expect(other.isBarHidden(), isTrue);
      await expectLater(
        other.initialize(isHidden: false),
        throwsA(isA<AlreadyInitializedError>()),
      );
    });
  });
}
