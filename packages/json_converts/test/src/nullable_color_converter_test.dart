// packages/json_converts/test/src/nullable_color_converter_test.dart
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:json_converts/json_converts.dart' show NullableColorConverter;

const _opaque = 0xFF112233;
const _translucent = 0x80FF0000;
const _transparent = 0x00000000;

void main() {
  group('NullableColorConverter', () {
    // Deliberately not `const`, so the constructor actually executes. A
    // `const NullableColorConverter()` is canonicalised at compile time and
    // never runs the constructor, which leaves its line uncovered in LCOV.
    // ignore: prefer_const_constructors
    final converter = NullableColorConverter();

    test('can be created as a compile-time constant', () {
      const a = NullableColorConverter();
      const b = NullableColorConverter();

      expect(identical(a, b), isTrue);
    });

    group('fromJson', () {
      test('returns null for null', () {
        expect(converter.fromJson(null), isNull);
      });

      test('builds the color from an opaque ARGB integer', () {
        expect(converter.fromJson(_opaque), const Color(_opaque));
      });

      test('keeps the alpha channel of a translucent ARGB integer', () {
        expect(converter.fromJson(_translucent), const Color(_translucent));
      });
    });

    group('toJson', () {
      test('returns null for null', () {
        expect(converter.toJson(null), isNull);
      });

      test('returns the ARGB integer of an opaque color', () {
        expect(converter.toJson(const Color(_opaque)), _opaque);
      });

      test('keeps the alpha channel of a translucent color', () {
        expect(converter.toJson(const Color(_translucent)), _translucent);
      });
    });

    group('round trip', () {
      test('null survives toJson then fromJson', () {
        expect(converter.fromJson(converter.toJson(null)), isNull);
      });

      for (final argb in <int>[_opaque, _translucent, _transparent]) {
        final hex = argb.toRadixString(16).padLeft(8, '0');

        test('0x$hex survives fromJson then toJson', () {
          expect(converter.toJson(converter.fromJson(argb)), argb);
        });
      }
    });
  });
}
