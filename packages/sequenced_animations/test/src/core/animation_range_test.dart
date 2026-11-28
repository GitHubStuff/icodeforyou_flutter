// packages/sequenced_animations/test/src/core/animation_range_test.dart

import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sequenced_animations/sequenced_animations.dart'
    show AnimationRange;

void main() {
  group('AnimationRange', () {
    test('supports compile-time const construction with default values', () {
      const range = AnimationRange(
        begin: 0.0,
        end: 1.0,
        duration: Duration(milliseconds: 300),
      );

      expect(range.begin, 0.0);
      expect(range.end, 1.0);
      expect(range.duration, const Duration(milliseconds: 300));
      expect(range.curve, Curves.linear);
      expect(range.onEnd, isNull);
    });

    test('retains explicitly provided curve and onEnd callback', () {
      var callbackCalled = false;
      void callback() => callbackCalled = true;

      final range = AnimationRange(
        begin: 10.0,
        end: 50.0,
        duration: const Duration(seconds: 1),
        curve: Curves.easeInOut,
        onEnd: callback,
      );

      expect(range.begin, 10.0);
      expect(range.end, 50.0);
      expect(range.duration, const Duration(seconds: 1));
      expect(range.curve, Curves.easeInOut);
      expect(range.onEnd, isNotNull);

      range.onEnd?.call();
      expect(callbackCalled, isTrue);
    });

    group('equality and hashCode', () {
      void testCallback() {}
      void otherCallback() {}

      final base = AnimationRange(
        begin: 0.0,
        end: 1.0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.bounceIn,
        onEnd: testCallback,
      );

      final identicalMatch = AnimationRange(
        begin: 0.0,
        end: 1.0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.bounceIn,
        onEnd: testCallback,
      );

      test('identical instance returns true', () {
        expect(base == base, isTrue);
      });

      test('equal instances with identical fields match', () {
        expect(base == identicalMatch, isTrue);
        expect(base.hashCode, identicalMatch.hashCode);
      });

      test('returns false when compared to non-AnimationRange object', () {
        // ignore: unrelated_type_equality_checks
        expect(base == 'some_string', isFalse);
      });

      test('differentiates by begin value', () {
        final other = AnimationRange(
          begin: 0.5,
          end: 1.0,
          duration: const Duration(milliseconds: 500),
          curve: Curves.bounceIn,
          onEnd: testCallback,
        );
        expect(base == other, isFalse);
        expect(base.hashCode, isNot(other.hashCode));
      });

      test('differentiates by end value', () {
        final other = AnimationRange(
          begin: 0.0,
          end: 0.8,
          duration: const Duration(milliseconds: 500),
          curve: Curves.bounceIn,
          onEnd: testCallback,
        );
        expect(base == other, isFalse);
        expect(base.hashCode, isNot(other.hashCode));
      });

      test('differentiates by duration', () {
        final other = AnimationRange(
          begin: 0.0,
          end: 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.bounceIn,
          onEnd: testCallback,
        );
        expect(base == other, isFalse);
        expect(base.hashCode, isNot(other.hashCode));
      });

      test('differentiates by curve', () {
        final other = AnimationRange(
          begin: 0.0,
          end: 1.0,
          duration: const Duration(milliseconds: 500),
          curve: Curves.decelerate,
          onEnd: testCallback,
        );
        expect(base == other, isFalse);
        expect(base.hashCode, isNot(other.hashCode));
      });

      test('differentiates by onEnd callback', () {
        final other = AnimationRange(
          begin: 0.0,
          end: 1.0,
          duration: const Duration(milliseconds: 500),
          curve: Curves.bounceIn,
          onEnd: otherCallback,
        );
        expect(base == other, isFalse);
        expect(base.hashCode, isNot(other.hashCode));
      });
    });

    group('toString', () {
      test('formats complete string representation correctly', () {
        const range = AnimationRange(
          begin: 1.5,
          end: 3.5,
          duration: Duration(seconds: 2),
          curve: Curves.linear,
        );

        expect(
          range.toString(),
          'AnimationRange(begin: 1.5, end: 3.5, duration: 0:00:02.000000, curve: _Linear, onEnd: null)',
        );
      });
    });
  });
}
