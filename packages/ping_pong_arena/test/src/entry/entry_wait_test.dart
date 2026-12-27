// packages/ping_pong_arena/test/src/entry/entry_wait_test.dart

import 'dart:math' show Random;

import 'package:flutter_test/flutter_test.dart';
import 'package:ping_pong_arena/src/entry/entry_wait.dart' show EntryWait;

/// Returns the given values from [nextDouble], in order.
class _ScriptedRandom extends Fake implements Random {
  _ScriptedRandom(List<double> values) : _values = values.iterator;

  final Iterator<double> _values;

  @override
  double nextDouble() => (_values..moveNext()).current;
}

void main() {
  const oneSecond = Duration(seconds: 1);
  const threeSeconds = Duration(seconds: 3);

  group('EntryWait', () {
    test('waits between 500 and 1500 ms by default', () {
      final wait = EntryWait();

      expect(wait.shortest, const Duration(milliseconds: 500));
      expect(wait.longest, const Duration(milliseconds: 1500));
    });

    test('spreads the waits between shortest and longest', () {
      final wait = EntryWait(
        shortest: oneSecond,
        longest: threeSeconds,
        random: _ScriptedRandom([0, 0.25, 0.5]),
      );

      expect(wait.next(), oneSecond);
      expect(wait.next(), const Duration(milliseconds: 1500));
      expect(wait.next(), const Duration(seconds: 2));
    });

    test('stays within its limits and varies', () {
      final wait = EntryWait(random: Random(1));
      final waits = [for (var i = 0; i < 1000; i++) wait.next()];

      expect(
        waits,
        everyElement(
          allOf(
            greaterThanOrEqualTo(wait.shortest),
            lessThanOrEqualTo(wait.longest),
          ),
        ),
      );
      expect(waits.toSet().length, greaterThan(1));
    });

    test('equal limits always give the same wait', () {
      final wait = EntryWait(shortest: oneSecond, longest: oneSecond);

      expect(wait.next(), oneSecond);
      expect(wait.next(), oneSecond);
    });

    test('rejects a negative shortest wait', () {
      expect(
        () => EntryWait(shortest: const Duration(milliseconds: -1)),
        throwsAssertionError,
      );
    });

    test('rejects a longest wait below the shortest', () {
      expect(
        () => EntryWait(shortest: threeSeconds, longest: oneSecond),
        throwsAssertionError,
      );
    });
  });
}
