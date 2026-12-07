// packages/dip_scale/test/src/dip_scale_test.dart

import 'package:dip_scale/dip_scale.dart' show DipScale;
import 'package:dip_scale/src/dip_scale.dart' show Spacing;
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// The whole scale, in its documented smallest-to-largest order.
  const scale = <double>[
    DipScale.none,
    DipScale.xs,
    DipScale.sm,
    DipScale.smd,
    DipScale.md,
    DipScale.lg,
    DipScale.xl,
    DipScale.xxl,
  ];

  group('DipScale', () {
    group('values', () {
      test('none is 0', () {
        expect(DipScale.none, equals(0));
      });

      test('xs is 4', () {
        expect(DipScale.xs, equals(4));
      });

      test('sm is 8', () {
        expect(DipScale.sm, equals(8));
      });

      test('smd is 12', () {
        expect(DipScale.smd, equals(12));
      });

      test('md is 16', () {
        expect(DipScale.md, equals(16));
      });

      test('lg is 24', () {
        expect(DipScale.lg, equals(24));
      });

      test('xl is 32', () {
        expect(DipScale.xl, equals(32));
      });

      test('xxl is 48', () {
        expect(DipScale.xxl, equals(48));
      });
    });

    group('invariants', () {
      test('every value is divisible by 4', () {
        for (final value in scale) {
          expect(
            value % 4,
            equals(0),
            reason: '$value must sit on the 4pt grid',
          );
        }
      });

      test('every value stays whole at 1.5x, 2x, and 3x densities', () {
        const densities = <double>[1.5, 2, 3];

        for (final value in scale) {
          for (final density in densities) {
            final physicalPixels = value * density;

            expect(
              physicalPixels,
              equals(physicalPixels.roundToDouble()),
              reason: '$value at ${density}x must not need subpixel rounding',
            );
          }
        }
      });

      test('the scale is strictly ascending', () {
        for (var i = 1; i < scale.length; i++) {
          expect(
            scale[i],
            greaterThan(scale[i - 1]),
            reason: 'step $i must be larger than step ${i - 1}',
          );
        }
      });

      test('no value is negative', () {
        for (final value in scale) {
          expect(value, greaterThanOrEqualTo(0));
        }
      });
    });
  });

  group('Spacing', () {
    test('is an alias of double', () {
      const Spacing gap = DipScale.md;

      expect(gap, isA<double>());
      expect(gap, equals(16));
    });

    test('accepts every DipScale value', () {
      for (final Spacing value in scale) {
        expect(scale, contains(value));
      }
    });
  });
}
