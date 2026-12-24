// plugins/status_bar_ios/test/status_bar_test.dart
import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';
import 'package:status_bar_ios/src/status_bar_ios_method_channel.dart'
    show MethodChannelStatusBarIos;
import 'package:status_bar_ios/status_bar_ios.dart'
    show StatusBar, StatusBarIosPlatform;

/// Records every call so the facade's forwarding can be asserted.
///
/// Extends (not merely implements) [StatusBarIosPlatform] so the token
/// check in the `instance` setter accepts it.
class _RecordingPlatform extends StatusBarIosPlatform {
  _RecordingPlatform({this.error});

  /// When non-null, [setVisibility] completes with this error.
  final Object? error;

  final List<bool> receivedIsHidden = <bool>[];

  @override
  Future<void> setVisibility({required bool isHidden}) {
    receivedIsHidden.add(isHidden);
    final failure = error;
    if (failure != null) {
      return Future<void>.error(failure);
    }
    return Future<void>.value();
  }
}

/// Implements the interface without extending it, so it carries no token
/// and must be rejected by the `instance` setter.
class _ImplementsOnlyPlatform implements StatusBarIosPlatform {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  late StatusBarIosPlatform originalInstance;

  setUp(() {
    originalInstance = StatusBarIosPlatform.instance;
  });

  tearDown(() {
    StatusBarIosPlatform.instance = originalInstance;
  });

  group('StatusBarIosPlatform.instance', () {
    test('defaults to the method-channel implementation', () {
      expect(StatusBarIosPlatform.instance, isA<MethodChannelStatusBarIos>());
    });

    test('accepts a subclass', () {
      final platform = _RecordingPlatform();

      StatusBarIosPlatform.instance = platform;

      expect(StatusBarIosPlatform.instance, same(platform));
    });

    test('rejects an implementation that does not extend the interface', () {
      expect(
        () => StatusBarIosPlatform.instance = _ImplementsOnlyPlatform(),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('StatusBar.setVisibility', () {
    late _RecordingPlatform platform;

    setUp(() {
      platform = _RecordingPlatform();
      StatusBarIosPlatform.instance = platform;
    });

    test('forwards isHidden: true', () async {
      await StatusBar.setVisibility(isHidden: true);

      expect(platform.receivedIsHidden, <bool>[true]);
    });

    test('forwards isHidden: false', () async {
      await StatusBar.setVisibility(isHidden: false);

      expect(platform.receivedIsHidden, <bool>[false]);
    });

    test('propagates a PlatformException from the implementation', () async {
      final exception = PlatformException(code: 'no_controller');
      StatusBarIosPlatform.instance = _RecordingPlatform(error: exception);

      await expectLater(
        StatusBar.setVisibility(isHidden: true),
        throwsA(same(exception)),
      );
    });

    // The facade does not check the platform; that is the caller's
    // responsibility. Where the iOS plugin is not registered, the channel
    // itself throws MissingPluginException.
    for (final targetPlatform in <TargetPlatform>[
      TargetPlatform.android,
      TargetPlatform.macOS,
    ]) {
      test('forwards on ${targetPlatform.name} instead of guarding', () async {
        debugDefaultTargetPlatformOverride = targetPlatform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);

        await StatusBar.setVisibility(isHidden: true);

        expect(platform.receivedIsHidden, <bool>[true]);
      });
    }
  });
}
