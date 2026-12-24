// packages/json_converts/test/src/duration_json_converter_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:json_converts/json_converts.dart' show DurationJsonConverter;

void main() {
  group('DurationJsonConverter', () {
    // Deliberately not `const`, so the constructor actually executes and its
    // line is covered in LCOV.
    // ignore: prefer_const_constructors
    final converter = DurationJsonConverter();

    test('can be created as a compile-time constant', () {
      const a = DurationJsonConverter();
      const b = DurationJsonConverter();

      expect(identical(a, b), isTrue);
    });

    test('fromJson reads the integer as microseconds', () {
      expect(converter.fromJson(1500000), const Duration(milliseconds: 1500));
    });

    test('toJson returns the number of microseconds', () {
      expect(converter.toJson(const Duration(milliseconds: 1500)), 1500000);
    });

    group('round trip', () {
      const durations = <String, Duration>{
        'zero': Duration.zero,
        'a sub-millisecond duration': Duration(microseconds: 1),
        'a long duration': Duration(days: 365, microseconds: 1),
        'a negative duration': Duration(seconds: -5),
      };

      for (final MapEntry(key: name, value: duration) in durations.entries) {
        test('$name survives toJson then fromJson', () {
          expect(converter.fromJson(converter.toJson(duration)), duration);
        });
      }
    });
  });
}
