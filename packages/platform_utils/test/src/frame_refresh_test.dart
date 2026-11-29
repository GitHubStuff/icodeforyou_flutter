// packages/platform_utils/test/src/frame_refresh_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:platform_utils/platform_utils.dart' show FrameRefreshRate;

void main() {
  group('FrameRefreshRate', () {
    group('values', () {
      test('declares the four supported rates in ascending fps order', () {
        expect(
          FrameRefreshRate.values,
          equals(const <FrameRefreshRate>[
            FrameRefreshRate.fps24,
            FrameRefreshRate.fps60,
            FrameRefreshRate.fps90,
            FrameRefreshRate.fps120,
          ]),
        );
      });

      test('fps24 is 24 fps at 41667 microseconds per frame', () {
        expect(FrameRefreshRate.fps24.fps, equals(24));
        expect(FrameRefreshRate.fps24.microseconds, equals(41667));
      });

      test('fps60 is 60 fps at 16667 microseconds per frame', () {
        expect(FrameRefreshRate.fps60.fps, equals(60));
        expect(FrameRefreshRate.fps60.microseconds, equals(16667));
      });

      test('fps90 is 90 fps at 11111 microseconds per frame', () {
        expect(FrameRefreshRate.fps90.fps, equals(90));
        expect(FrameRefreshRate.fps90.microseconds, equals(11111));
      });

      test('fps120 is 120 fps at 8333 microseconds per frame', () {
        expect(FrameRefreshRate.fps120.fps, equals(120));
        expect(FrameRefreshRate.fps120.microseconds, equals(8333));
      });
    });

    group('microseconds', () {
      test('is one second divided by fps, rounded, for every rate', () {
        for (final rate in FrameRefreshRate.values) {
          expect(
            rate.microseconds,
            equals((Duration.microsecondsPerSecond / rate.fps).round()),
            reason: '${rate.name} must hold its rounded frame interval',
          );
        }
      });

      test('shrinks as fps grows', () {
        const rates = FrameRefreshRate.values;

        for (var i = 1; i < rates.length; i++) {
          expect(rates[i].fps, greaterThan(rates[i - 1].fps));
          expect(
            rates[i].microseconds,
            lessThan(rates[i - 1].microseconds),
          );
        }
      });
    });

    group('duration', () {
      test('is built from microseconds for every rate', () {
        for (final rate in FrameRefreshRate.values) {
          expect(
            rate.duration,
            equals(Duration(microseconds: rate.microseconds)),
            reason: '${rate.name} duration must match its microseconds',
          );
        }
      });

      test('fps24 is 41.667 ms', () {
        expect(
          FrameRefreshRate.fps24.duration,
          equals(const Duration(microseconds: 41667)),
        );
      });

      test('fps60 is 16.667 ms', () {
        expect(
          FrameRefreshRate.fps60.duration,
          equals(const Duration(microseconds: 16667)),
        );
      });

      test('fps90 is 11.111 ms', () {
        expect(
          FrameRefreshRate.fps90.duration,
          equals(const Duration(microseconds: 11111)),
        );
      });

      test('fps120 is 8.333 ms', () {
        expect(
          FrameRefreshRate.fps120.duration,
          equals(const Duration(microseconds: 8333)),
        );
      });
    });

    group('preset', () {
      test('is the fps60 frame interval', () {
        expect(
          FrameRefreshRate.preset,
          equals(FrameRefreshRate.fps60.duration),
        );
      });

      test('is 16667 microseconds', () {
        expect(
          FrameRefreshRate.preset,
          equals(const Duration(microseconds: 16667)),
        );
      });
    });
  });
}
