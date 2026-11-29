// packages/launch_splash_screen/test/src/cubit/launch_splash_cubit_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:launch_splash_screen/src/cubit/launch_splash_cubit.dart';
import 'package:launch_splash_screen/src/cubit/launch_splash_state.dart';

void main() {
  group('LaunchSplashCubit', () {
    group('constructor', () {
      test('asserts when timeoutDuration is below splashDuration plus '
          'minimumTimeoutMargin', () {
        const splashDuration = Duration(milliseconds: 750);

        expect(
          () => LaunchSplashCubit(
            splashDuration: splashDuration,
            timeoutDuration:
                splashDuration +
                minimumTimeoutMargin -
                const Duration(milliseconds: 1),
            tasks: const [],
          ),
          throwsA(
            isA<AssertionError>().having(
              (error) => error.message,
              'message',
              'timeoutDuration must be at least splashDuration + '
                  '${minimumTimeoutMargin.inMilliseconds}ms',
            ),
          ),
        );
      });
    });
  });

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
