// packages/launch_splash_screen/test/src/cubit/launch_splash_cubit_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:launch_splash_screen/src/cubit/launch_splash_state.dart';

void main() {
  group('LaunchSplashState', () {
    group('LaunchSplashShowing', () {
      test('has empty props', () {
        expect(const LaunchSplashShowing().props, isEmpty);
      });

      test('supports value equality', () {
        expect(const LaunchSplashShowing(), const LaunchSplashShowing());
      });
    });

    group('LaunchSplashWaiting', () {
      test('has empty props', () {
        expect(const LaunchSplashWaiting().props, isEmpty);
      });

      test('supports value equality', () {
        expect(const LaunchSplashWaiting(), const LaunchSplashWaiting());
      });
    });

    group('LaunchSplashCompleted', () {
      test('has empty props', () {
        expect(const LaunchSplashCompleted().props, isEmpty);
      });

      test('supports value equality', () {
        expect(const LaunchSplashCompleted(), const LaunchSplashCompleted());
      });
    });

    group('LaunchSplashFailed', () {
      final error = Exception('boom');
      final stackTrace = StackTrace.current;

      test('props are error and stackTrace', () {
        expect(
          LaunchSplashFailed(error, stackTrace).props,
          <Object?>[error, stackTrace],
        );
      });

      test('supports value equality', () {
        expect(
          LaunchSplashFailed(error, stackTrace),
          LaunchSplashFailed(error, stackTrace),
        );
      });

      test('differs when error differs', () {
        expect(
          LaunchSplashFailed(error, stackTrace),
          isNot(LaunchSplashFailed(Exception('other'), stackTrace)),
        );
      });
    });

    test('distinct state types are not equal', () {
      expect(
        const LaunchSplashShowing(),
        isNot(const LaunchSplashWaiting()),
      );
      expect(
        const LaunchSplashWaiting(),
        isNot(const LaunchSplashCompleted()),
      );
    });
  });
}
