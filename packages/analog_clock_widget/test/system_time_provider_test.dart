// packages/analog_clock_widget/test/src/system_time_provider_test.dart

// Const instances are canonicalized to one object, which would satisfy
// identical() and never reach the runtimeType comparison.
// ignore_for_file: prefer_const_constructors

import 'package:analog_clock_widget/src/analog_clock.dart'
    show SystemTimeProvider, TimeProvider;
import 'package:flutter_test/flutter_test.dart';

class _FixedTimeProvider implements TimeProvider {
  @override
  DateTime get now => DateTime.utc(2026);
}

void main() {
  group('SystemTimeProvider', () {
    test('now returns the current time', () {
      final before = DateTime.now();
      final now = SystemTimeProvider().now;
      final after = DateTime.now();

      expect(now.isBefore(before), isFalse);
      expect(now.isAfter(after), isFalse);
    });

    test('equals itself', () {
      final provider = SystemTimeProvider();

      expect(provider == provider, isTrue);
    });

    test('equals another instance with the same hashCode', () {
      final first = SystemTimeProvider();
      final second = SystemTimeProvider();

      expect(identical(first, second), isFalse);
      expect(first == second, isTrue);
      expect(first.hashCode, second.hashCode);
    });

    test('does not equal a different TimeProvider', () {
      final TimeProvider provider = SystemTimeProvider();

      expect(provider == _FixedTimeProvider(), isFalse);
    });
  });
}
